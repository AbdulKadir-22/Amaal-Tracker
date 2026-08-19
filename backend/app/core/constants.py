from enum import Enum


class GenderEnum(str, Enum):
    MALE = "male"
    FEMALE = "female"


class OTPPurposeEnum(str, Enum):
    VERIFY_EMAIL = "verify_email"
    PASSWORD_RESET = "password_reset"


class TokenTypeEnum(str, Enum):
    ACCESS = "access"
    REFRESH = "refresh"
    RESET = "reset"
