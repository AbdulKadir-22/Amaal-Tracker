from typing import Any, Optional
from pydantic import BaseModel, Field, field_validator
from app.core.constants import OTPPurposeEnum
from app.common.validators import validate_email_format, validate_password_strength
from app.features.user.schemas import UserProfileResponse


class RegisterRequest(BaseModel):
    """Schema for user registration."""
    name: str = Field(..., min_length=2, max_length=100, description="Full user name")
    email: str = Field(..., description="User email address")
    password: str = Field(..., description="User account password")

    @field_validator("email")
    @classmethod
    def check_email(cls, v: str) -> str:
        return validate_email_format(v)

    @field_validator("password")
    @classmethod
    def check_password(cls, v: str) -> str:
        return validate_password_strength(v)


class LoginRequest(BaseModel):
    """Schema for user password login."""
    email: str = Field(..., description="User email address")
    password: str = Field(..., description="User account password")

    @field_validator("email")
    @classmethod
    def check_email(cls, v: str) -> str:
        return validate_email_format(v)


class OAuthRequest(BaseModel):
    """Schema for Supabase OAuth login (Google sign-in)."""
    provider: str = Field("google", description="OAuth provider name (e.g. google)")
    supabase_access_token: str = Field(..., description="Supabase-issued access token from frontend")


class SendOTPRequest(BaseModel):
    """Schema for requesting an OTP (email verification or password reset)."""
    email: str = Field(..., description="Target email address")
    purpose: OTPPurposeEnum = Field(..., description="OTP purpose: verify_email or password_reset")

    @field_validator("purpose", mode="before")
    @classmethod
    def normalize_purpose(cls, v: Any) -> Any:
        if isinstance(v, str):
            clean_v = v.strip().lower()
            if clean_v in ("reset_password", "password_reset"):
                return OTPPurposeEnum.PASSWORD_RESET
            if clean_v in ("verify_email", "verify_account"):
                return OTPPurposeEnum.VERIFY_EMAIL
        return v

    @field_validator("email")
    @classmethod
    def check_email(cls, v: str) -> str:
        return validate_email_format(v)


class VerifyOTPRequest(BaseModel):
    """Schema for verifying an OTP code."""
    email: str = Field(..., description="User email address")
    otp: Optional[str] = Field(None, description="Numeric OTP code")
    code: Optional[str] = Field(None, description="Numeric OTP code alias")
    purpose: OTPPurposeEnum = Field(..., description="OTP purpose being verified")

    @field_validator("purpose", mode="before")
    @classmethod
    def normalize_purpose(cls, v: Any) -> Any:
        if isinstance(v, str):
            clean_v = v.strip().lower()
            if clean_v in ("reset_password", "password_reset"):
                return OTPPurposeEnum.PASSWORD_RESET
            if clean_v in ("verify_email", "verify_account"):
                return OTPPurposeEnum.VERIFY_EMAIL
        return v

    @field_validator("email")
    @classmethod
    def check_email(cls, v: str) -> str:
        return validate_email_format(v)

    @property
    def otp_code(self) -> str:
        return self.otp or self.code or ""


class TokenResponse(BaseModel):
    """Schema for access and refresh token response."""
    access_token: str = Field(..., description="JWT access token")
    refresh_token: str = Field(..., description="JWT refresh token")
    token_type: str = Field("bearer", description="Token type")
    expires_in: int = Field(..., description="Access token expiration time in seconds")


class RefreshTokenRequest(BaseModel):
    """Schema for token refresh request."""
    refresh_token: str = Field(..., description="JWT refresh token")


class VerifyOTPResponse(BaseModel):
    """Response schema following successful OTP verification."""
    message: str = Field(..., description="Status message")
    reset_token: Optional[str] = Field(None, description="Short-lived reset token for password_reset flow")
    tokens: Optional[TokenResponse] = Field(None, description="Session tokens if auto-login is performed")


class ForgotPasswordRequest(BaseModel):
    """Schema for initiation of password reset flow."""
    email: str = Field(..., description="Target user email address")

    @field_validator("email")
    @classmethod
    def check_email(cls, v: str) -> str:
        return validate_email_format(v)


class ResetPasswordRequest(BaseModel):
    """Schema for updating password using a verified reset token."""
    email: str = Field(..., description="User email address")
    reset_token: str = Field(..., description="Reset token obtained from verify-otp endpoint")
    new_password: str = Field(..., description="New account password")

    @field_validator("email")
    @classmethod
    def check_email(cls, v: str) -> str:
        return validate_email_format(v)

    @field_validator("new_password")
    @classmethod
    def check_password(cls, v: str) -> str:
        return validate_password_strength(v)


class RegisterResponse(BaseModel):
    """Response schema after registration."""
    user: UserProfileResponse
    message: str = Field(..., description="Next step guidance for the user")
