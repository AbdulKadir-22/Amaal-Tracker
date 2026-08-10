from fastapi import APIRouter, Depends, status
from sqlalchemy.ext.asyncio import AsyncSession

from app.database.session import get_db
from app.common.responses import success_response
from app.features.auth.schemas import (
    RegisterRequest,
    LoginRequest,
    RefreshTokenRequest,
    OAuthRequest,
    SendOTPRequest,
    VerifyOTPRequest,
    ForgotPasswordRequest,
    ResetPasswordRequest,
)
from app.features.auth.service import AuthService

router = APIRouter()


@router.post(
    "/register",
    status_code=status.HTTP_201_CREATED,
    summary="Register new user",
    description="Create a new user account in unverified state and send an email verification OTP."
)
async def register(
    payload: RegisterRequest,
    db: AsyncSession = Depends(get_db)
):
    """
    Register a new user account.

    - Auth Requirement: None (Public)
    - Flow: Check email -> Hash password -> Create unverified user -> Send verification OTP -> Return status
    """
    service = AuthService(db)
    result = await service.register(payload)
    return success_response(
        data=result.model_dump(mode="json"),
        message=result.message,
        status_code=status.HTTP_201_CREATED
    )


@router.post(
    "/login",
    summary="User password login",
    description="Authenticate user with email and password, returning JWT access and refresh tokens."
)
async def login(
    payload: LoginRequest,
    db: AsyncSession = Depends(get_db)
):
    """
    Authenticate user using email and password credentials.

    - Auth Requirement: None (Public)
    - Flow: Verify email & password -> Check email verification status -> Issue JWT tokens -> Return token envelope
    """
    service = AuthService(db)
    tokens = await service.login(payload)
    return success_response(
        data=tokens.model_dump(mode="json"),
        message="Login successful"
    )


@router.post(
    "/refresh",
    summary="Refresh access token",
    description="Exchange valid refresh token for a new JWT access token and refresh token."
)
async def refresh_token(
    payload: RefreshTokenRequest,
    db: AsyncSession = Depends(get_db)
):
    service = AuthService(db)
    tokens = await service.refresh_token(payload.refresh_token)
    return success_response(
        data=tokens.model_dump(mode="json"),
        message="Token refreshed successfully"
    )


@router.post(
    "/oauth",
    summary="Supabase OAuth authentication",
    description="Authenticate or register user using a server-side verified Supabase OAuth access token (Google sign-in)."
)
async def oauth_login(
    payload: OAuthRequest,
    db: AsyncSession = Depends(get_db)
):
    """
    Authenticate user using Supabase Google OAuth access token.

    - Auth Requirement: None (Public)
    - Flow: Verify Supabase token -> Find or create user (marked verified) -> Issue application tokens -> Return token envelope
    """
    service = AuthService(db)
    tokens = await service.oauth_login(payload)
    return success_response(
        data=tokens.model_dump(mode="json"),
        message="OAuth authentication successful"
    )


@router.post(
    "/send-otp",
    summary="Send OTP code",
    description="Dispatch numeric OTP code via transactional email for email verification or password reset, with rate limiting."
)
async def send_otp(
    payload: SendOTPRequest,
    db: AsyncSession = Depends(get_db)
):
    """
    Request generation and email delivery of an OTP code.

    - Auth Requirement: None (Public)
    - Flow: Rate limit check (60s cooldown) -> Generate 6-digit OTP -> Save hash to DB -> Send via Resend -> Return success message
    """
    service = AuthService(db)
    msg = await service.send_otp(email=payload.email, purpose=payload.purpose.value)
    return success_response(message=msg)


@router.post(
    "/verify-otp",
    summary="Verify OTP code",
    description="Validate OTP code for email verification or password reset. Single use, attempt count tracked."
)
async def verify_otp(
    payload: VerifyOTPRequest,
    db: AsyncSession = Depends(get_db)
):
    """
    Verify submitted OTP code against active token records.

    - Auth Requirement: None (Public)
    - Flow: Check expiration & attempts -> Constant-time hash check -> Invalidate OTP -> Execute purpose action -> Return response
    """
    service = AuthService(db)
    result = await service.verify_otp(payload)
    return success_response(
        data=result.model_dump(mode="json"),
        message=result.message
    )


@router.post(
    "/forgot-password",
    summary="Initiate forgot password",
    description="Request a password reset OTP for a registered email address. Returns generic success message to prevent user enumeration."
)
async def forgot_password(
    payload: ForgotPasswordRequest,
    db: AsyncSession = Depends(get_db)
):
    """
    Initiate password reset flow by sending OTP code to email if user exists.

    - Auth Requirement: None (Public)
    - Flow: Lookup email -> Send reset OTP if exists -> Return generic success response
    """
    service = AuthService(db)
    msg = await service.forgot_password(payload)
    return success_response(message=msg)


@router.post(
    "/reset-password",
    summary="Reset password",
    description="Update user password using a verified reset token obtained from the verify-otp endpoint."
)
async def reset_password(
    payload: ResetPasswordRequest,
    db: AsyncSession = Depends(get_db)
):
    """
    Reset user account password.

    - Auth Requirement: Verified Reset Token (obtained from verify-otp)
    - Flow: Validate reset token & email -> Hash new password -> Update database record -> Return status
    """
    service = AuthService(db)
    msg = await service.reset_password(payload)
    return success_response(message=msg)
