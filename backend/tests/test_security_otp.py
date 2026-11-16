import pytest
from app.core import security


def test_otp_generation_and_hashing():
    code = security.generate_otp_code(6)
    assert len(code) == 6
    assert code.isdigit()

    hashed = security.hash_otp_code(code)
    assert hashed.startswith("hmac_sha256$")

    # Verify matching code succeeds
    assert security.verify_otp_code(code, hashed) is True

    # Verify mismatched code fails
    assert security.verify_otp_code("999999", hashed) is False

    # Verify empty values fail safely
    assert security.verify_otp_code("", hashed) is False
    assert security.verify_otp_code(code, "") is False


def test_otp_backward_compatibility():
    # If a bcrypt hash exists in DB, it should still verify properly
    plain = "123456"
    bcrypt_hash = security.hash_password(plain)
    assert security.verify_otp_code(plain, bcrypt_hash) is True
    assert security.verify_otp_code("654321", bcrypt_hash) is False
