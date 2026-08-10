from typing import Optional
from pydantic import BaseModel, Field, field_validator
from app.core.constants import OTPPurposeEnum
from app.common.validators import validate_email_format, validate_password_strength
from app.features.user.schemas import UserProfileResponse


class RegisterRequest(BaseModel):
    """Schema for user registration."""
    # TODO(yusu): confirm field - name validation length
    name: str = Field(..., min_length=2, max_length=100, description="Full user name")
    # TODO(yusu): confirm field - email validation requirements
    email: str = Field(..., description="User email address")
    # TODO(yusu): confirm field - password strength requirements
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
    # TODO(yusu): confirm field - email case sensitivity
    email: str = Field(..., description="User email address")
    # TODO(yusu): confirm field - password validation
    password: str = Field(..., description="User account password")

    @field_validator("email")
    @classmethod
    def check_email(cls, v: str) -> str:
        return validate_email_format(v)


class OAuthRequest(BaseModel):
    """Schema for Supabase OAuth login (Google sign-in)."""
    # TODO(yusu): confirm field - supported OAuth providers list
    provider: str = Field("google", description="OAuth provider name (e.g. google)")
    # TODO(yusu): confirm field - token field naming
    supabase_access_token: str = Field(..., description="Supabase-issued access token from frontend")


class SendOTPRequest(BaseModel):
    """Schema for requesting an OTP (email verification or password reset)."""
    # TODO(yusu): confirm field - email validator
    email: str = Field(..., description="Target email address")
    # TODO(yusu): confirm field - allowed OTP purposes
    purpose: OTPPurposeEnum = Field(..., description="OTP purpose: verify_email or password_reset")

    @field_validator("email")
    @classmethod
    def check_email(cls, v: str) -> str:
        return validate_email_format(v)


class VerifyOTPRequest(BaseModel):
    """Schema for verifying an OTP code."""
    # TODO(yusu): confirm field - email format
    email: str = Field(..., description="User email address")
    # TODO(yusu): confirm field - OTP length and numeric constraints
    otp: str = Field(..., min_length=4, max_length=10, description="Numeric OTP code")
    # TODO(yusu): confirm field - purpose matching requirement
    purpose: OTPPurposeEnum = Field(..., description="OTP purpose being verified")

    @field_validator("email")
    @classmethod
    def check_email(cls, v: str) -> str:
        return validate_email_format(v)


class TokenResponse(BaseModel):
    """Schema for access and refresh token response."""
    # TODO(yusu): confirm field - access token name & duration
    access_token: str = Field(..., description="JWT access token")
    # TODO(yusu): confirm field - refresh token duration
    refresh_token: str = Field(..., description="JWT refresh token")
    token_type: str = Field("bearer", description="Token type")
    expires_in: int = Field(..., description="Access token expiration time in seconds")


class VerifyOTPResponse(BaseModel):
    """Response schema following successful OTP verification."""
    # TODO(yusu): confirm field - response message string
    message: str = Field(..., description="Status message")
    # TODO(yusu): confirm field - reset token returned for password_reset flow
    reset_token: Optional[str] = Field(None, description="Short-lived reset token for password_reset flow")
    # TODO(yusu): confirm field - tokens issued upon email verification (if auto-login enabled)
    tokens: Optional[TokenResponse] = Field(None, description="Session tokens if auto-login is performed")


class ForgotPasswordRequest(BaseModel):
    """Schema for initiation of password reset flow."""
    # TODO(yusu): confirm field - email requirement
    email: str = Field(..., description="Target user email address")

    @field_validator("email")
    @classmethod
    def check_email(cls, v: str) -> str:
        return validate_email_format(v)


class ResetPasswordRequest(BaseModel):
    """Schema for updating password using a verified reset token."""
    # TODO(yusu): confirm field - email address matching reset token
    email: str = Field(..., description="User email address")
    # TODO(yusu): confirm field - reset token validation
    reset_token: str = Field(..., description="Reset token obtained from verify-otp endpoint")
    # TODO(yusu): confirm field - new password strength policy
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
