from typing import Any, Optional


class AppException(Exception):
    """Base application exception for all domain-level errors."""
    def __init__(
        self,
        message: str = "An unexpected error occurred",
        status_code: int = 400,
        details: Optional[Any] = None
    ):
        self.message = message
        self.status_code = status_code
        self.details = details
        super().__init__(self.message)


class UserAlreadyExistsError(AppException):
    def __init__(self, message: str = "User with this email already exists"):
        super().__init__(message=message, status_code=409)


class UserNotFoundError(AppException):
    def __init__(self, message: str = "User not found"):
        super().__init__(message=message, status_code=404)


class InvalidCredentialsError(AppException):
    def __init__(self, message: str = "Invalid email or password"):
        super().__init__(message=message, status_code=401)


class UserNotVerifiedError(AppException):
    def __init__(self, message: str = "Account is not verified. Please verify your email first."):
        super().__init__(message=message, status_code=403)


class OTPExpiredError(AppException):
    def __init__(self, message: str = "OTP code has expired. Please request a new one."):
        super().__init__(message=message, status_code=400)


class OTPMismatchError(AppException):
    def __init__(self, message: str = "Invalid OTP code"):
        super().__init__(message=message, status_code=400)


class OTPRateLimitError(AppException):
    def __init__(self, message: str = "Please wait at least 60 seconds before requesting another OTP."):
        super().__init__(message=message, status_code=429)


class OTPMaxAttemptsError(AppException):
    def __init__(self, message: str = "Maximum OTP verification attempts exceeded. Please request a new OTP."):
        super().__init__(message=message, status_code=400)


class InvalidTokenError(AppException):
    def __init__(self, message: str = "Invalid or expired token"):
        super().__init__(message=message, status_code=401)


class OAuthVerificationError(AppException):
    def __init__(self, message: str = "Failed to verify OAuth token with provider"):
        super().__init__(message=message, status_code=401)
