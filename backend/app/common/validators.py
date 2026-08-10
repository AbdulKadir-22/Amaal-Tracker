import re


def validate_email_format(email: str) -> str:
    """Validate email format using regex."""
    if not email:
        raise ValueError("Email cannot be empty")
    cleaned_email = email.strip().lower()
    email_regex = r"^[^@\s]+@[^@\s]+\.[^@\s]+$"
    if not re.match(email_regex, cleaned_email):
        raise ValueError("Invalid email format")
    return cleaned_email


def validate_password_strength(password: str) -> str:
    """
    Validate password strength requirements:
    - At least 8 characters
    - Contains at least 1 digit or special character
    """
    if not password:
        raise ValueError("Password cannot be empty")
    if len(password) < 8:
        raise ValueError("Password must be at least 8 characters long")
    if not re.search(r"[\d\W]", password):
        raise ValueError("Password must contain at least one number or special character")
    return password
