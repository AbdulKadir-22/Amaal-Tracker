from datetime import datetime, timedelta, timezone
from typing import Dict, Any, Optional

from sqlalchemy.ext.asyncio import AsyncSession

from app.core.config import settings
from app.core.constants import OTPPurposeEnum, TokenTypeEnum
from app.core.exceptions import (
    UserAlreadyExistsError,
    UserNotFoundError,
    InvalidCredentialsError,
    UserNotVerifiedError,
    OTPExpiredError,
    OTPMismatchError,
    OTPRateLimitError,
    OTPMaxAttemptsError,
    InvalidTokenError,
)
from app.core import security
from app.common.email.resend_client import resend_client
from app.features.user.repository import UserRepository
from app.features.user.schemas import UserProfileResponse
from app.features.auth.repository import OTPRepository
from app.features.auth.schemas import (
    RegisterRequest,
    RegisterResponse,
    LoginRequest,
    OAuthRequest,
    SendOTPRequest,
    VerifyOTPRequest,
    VerifyOTPResponse,
    ForgotPasswordRequest,
    ResetPasswordRequest,
    TokenResponse,
)


class AuthService:
    """Business logic service for all authentication and password management flows."""

    def __init__(self, db: AsyncSession):
        self.db = db
        self.user_repo = UserRepository(db)
        self.otp_repo = OTPRepository(db)

    async def register(self, dto: RegisterRequest) -> RegisterResponse:
        """
        Register a new user account.
        Checks email uniqueness, hashes password, creates unverified user record,
        and triggers OTP verification email by default.
        """
        existing_user = await self.user_repo.get_by_email(dto.email)
        if existing_user:
            if not existing_user.is_verified:
                raise UserNotVerifiedError("Account email is not verified. Please verify your email before logging in.")
            raise UserAlreadyExistsError("A user with this email address already exists")

        hashed_password = await security.async_hash_password(dto.password)

        # Create user record in unverified state (is_verified = False)
        # TODO: decide verification requirement - flip default is_verified if immediate login allowed
        user = await self.user_repo.create({
            "name": dto.name,
            "email": dto.email,
            "hashed_password": hashed_password,
            "is_verified": False
        })

        # Generate & send email verification OTP
        await self.send_otp(email=dto.email, purpose=OTPPurposeEnum.VERIFY_EMAIL.value)

        user_profile = UserProfileResponse.model_validate(user)
        return RegisterResponse(
            user=user_profile,
            message="Registration successful. Please verify your email using the OTP sent to your email address."
        )

    async def login(self, dto: LoginRequest) -> TokenResponse:
        """
        Authenticate user with email and password.
        Validates credentials and email verification state, then issues access & refresh tokens.
        """
        user = await self.user_repo.get_by_email(dto.email)
        if not user:
            raise InvalidCredentialsError("Invalid email or password credentials")

        is_valid = await security.async_verify_password(dto.password, user.hashed_password or "")
        if not is_valid:
            raise InvalidCredentialsError("Invalid email or password credentials")

        if not user.is_verified:
            raise UserNotVerifiedError("Account email is not verified. Please verify your email before logging in.")

        access_token = security.create_access_token(subject=user.id)
        refresh_token = security.create_refresh_token(subject=user.id)

        return TokenResponse(
            access_token=access_token,
            refresh_token=refresh_token,
            token_type="bearer",
            expires_in=settings.ACCESS_TOKEN_EXPIRE_MINUTES * 60
        )

    async def refresh_token(self, refresh_token_str: str) -> TokenResponse:
        """
        Validate refresh token and issue new access & refresh tokens.
        """
        payload = security.decode_token(refresh_token_str, expected_type=TokenTypeEnum.REFRESH.value)
        user_id = payload.get("sub")
        if not user_id:
            raise InvalidTokenError("Invalid refresh token payload")

        user = await self.user_repo.get_by_id(user_id)
        if not user or not user.is_active:
            raise InvalidTokenError("User account inactive or missing")

        new_access_token = security.create_access_token(subject=user.id)
        new_refresh_token = security.create_refresh_token(subject=user.id)

        return TokenResponse(
            access_token=new_access_token,
            refresh_token=new_refresh_token,
            token_type="bearer",
            expires_in=settings.ACCESS_TOKEN_EXPIRE_MINUTES * 60
        )

    async def oauth_login(self, dto: OAuthRequest) -> TokenResponse:
        """
        Authenticate or register user via Supabase OAuth (Google sign-in).
        Verifies Supabase access token, creates verified user if missing, and issues tokens.
        """
        payload = await security.verify_supabase_token(dto.supabase_access_token)
        email = payload["email"]
        name = payload.get("name") or email.split("@")[0]

        user = await self.user_repo.get_by_email(email)

        if not user:
            # Google has already verified the email, so mark is_verified=True immediately
            user = await self.user_repo.create({
                "name": name,
                "email": email,
                "hashed_password": None,
                "is_verified": True
            })
        elif not user.is_verified:
            user = await self.user_repo.mark_verified(user)

        access_token = security.create_access_token(subject=user.id)
        refresh_token = security.create_refresh_token(subject=user.id)

        return TokenResponse(
            access_token=access_token,
            refresh_token=refresh_token,
            token_type="bearer",
            expires_in=settings.ACCESS_TOKEN_EXPIRE_MINUTES * 60
        )

    async def send_otp(self, email: str, purpose: str) -> str:
        """
        Generate and dispatch OTP via email with rate limiting.
        Enforces 60-second cooldown between requests per email+purpose.
        """
        email = email.strip().lower()
        now = datetime.now(timezone.utc)

        # Check rate limiting: reject if unexpired OTP was issued less than 60 seconds ago
        latest_otp = await self.otp_repo.get_latest_otp(email, purpose)
        if latest_otp:
            time_since_creation = (now - latest_otp.created_at.replace(tzinfo=timezone.utc)).total_seconds()
            if time_since_creation < settings.OTP_RATE_LIMIT_SECONDS:
                raise OTPRateLimitError(
                    f"Please wait {int(settings.OTP_RATE_LIMIT_SECONDS - time_since_creation)} seconds before requesting another OTP."
                )

        # Generate new 6-digit OTP code and hash it for storage
        otp_code = security.generate_otp_code(6)
        hashed_otp = security.hash_otp_code(otp_code)
        expires_at = now + timedelta(minutes=settings.OTP_EXPIRE_MINUTES)

        # Batch: Invalidate existing active OTPs and persist the new OTP in the current transaction
        await self.otp_repo.invalidate_all_active_otps(email, purpose)
        await self.otp_repo.create_otp({
            "email": email,
            "otp_code_hash": hashed_otp,
            "purpose": purpose,
            "expires_at": expires_at
        })

        # Send OTP code via Resend transactional email wrapper (asynchronously offloaded)
        await resend_client.send_otp_email_async(to_email=email, otp_code=otp_code, purpose=purpose)

        return "Verification OTP has been sent to your email address."

    async def verify_otp(self, dto: VerifyOTPRequest) -> VerifyOTPResponse:
        """
        Verify an OTP code.
        Handles attempt counter, lockout after max retries, single-use invalidation,
        and purpose-specific actions (email verification or password reset token generation).
        """
        email = dto.email.strip().lower()
        active_otp = await self.otp_repo.get_latest_active_otp(email, dto.purpose.value)

        if not active_otp:
            raise OTPExpiredError("OTP has expired or is invalid. Please request a new code.")

        if active_otp.attempts >= settings.OTP_MAX_ATTEMPTS:
            await self.otp_repo.mark_as_used(active_otp)
            raise OTPMaxAttemptsError("Maximum verification attempts exceeded. Please request a new OTP.")

        is_valid = security.verify_otp_code(dto.otp_code, active_otp.otp_code_hash)
        if not is_valid:
            await self.otp_repo.increment_attempts(active_otp)
            raise OTPMismatchError("Invalid OTP code. Please check and try again.")

        # Single-use enforcement: mark OTP record as used
        await self.otp_repo.mark_as_used(active_otp)

        if dto.purpose == OTPPurposeEnum.VERIFY_EMAIL:
            # Fetch user to mark verified and issue session tokens
            user = await self.user_repo.get_by_email(email)
            tokens: Optional[TokenResponse] = None
            if user:
                await self.user_repo.mark_verified(user)
                # Auto-issue session tokens upon successful verification
                access_token = security.create_access_token(subject=user.id)
                refresh_token = security.create_refresh_token(subject=user.id)
                tokens = TokenResponse(
                    access_token=access_token,
                    refresh_token=refresh_token,
                    token_type="bearer",
                    expires_in=settings.ACCESS_TOKEN_EXPIRE_MINUTES * 60
                )

            return VerifyOTPResponse(
                message="Email address verified successfully.",
                reset_token=None,
                tokens=tokens
            )

        elif dto.purpose == OTPPurposeEnum.PASSWORD_RESET:
            # Issue short-lived reset token required for reset-password endpoint
            # Note: No user lookup needed here; reset token encodes verified email
            reset_token = security.create_reset_token(email)
            return VerifyOTPResponse(
                message="OTP verified successfully. You may now reset your password.",
                reset_token=reset_token,
                tokens=None
            )

        raise InvalidTokenError("Unsupported OTP purpose")

    async def forgot_password(self, dto: ForgotPasswordRequest) -> str:
        """
        Initiate forgot password flow.
        Generates and sends password reset OTP if user exists, but always returns generic message.
        """
        user = await self.user_repo.get_by_email(dto.email)
        if user:
            try:
                await self.send_otp(email=dto.email, purpose=OTPPurposeEnum.PASSWORD_RESET.value)
            except OTPRateLimitError:
                pass  # Suppress rate limit error on generic message response

        return "If an account exists with this email, a password reset code has been sent."

    async def reset_password(self, dto: ResetPasswordRequest) -> str:
        """
        Reset user password using a verified reset token.
        Validates token payload, updates password hash, and invalidates token.
        """
        payload = security.decode_token(dto.reset_token, expected_type=TokenTypeEnum.RESET.value)
        token_email = payload.get("email")

        if not token_email or token_email.strip().lower() != dto.email.strip().lower():
            raise InvalidTokenError("Reset token is invalid or does not match specified email")

        user = await self.user_repo.get_by_email(dto.email)
        if not user:
            raise UserNotFoundError("User account not found")

        hashed_password = await security.async_hash_password(dto.new_password)
        await self.user_repo.update_password(user, hashed_password)

        return "Password reset successfully. You can now log in with your new password."
