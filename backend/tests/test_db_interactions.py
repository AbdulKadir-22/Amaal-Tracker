import asyncio
import pytest
from datetime import datetime, timezone
from unittest.mock import AsyncMock, MagicMock, patch

from app.core.constants import OTPPurposeEnum, GenderEnum
from app.features.auth.service import AuthService
from app.features.auth.schemas import VerifyOTPRequest
from app.features.auth.models import OTPToken
from app.features.user.models import User
from app.features.user.service import UserService
from app.features.user.schemas import UserProfileUpdateRequest
from app.core.security import hash_otp_code


def test_update_profile_no_refresh_or_requery():
    async def run():
        db = AsyncMock()
        service = UserService(db)

        now = datetime.now(timezone.utc)
        user = User(
            id="usr_123",
            name="Old Name",
            email="test@example.com",
            gender=GenderEnum.MALE.value,
            date_of_birth=now,
            country="Old Country",
            is_verified=True,
            created_at=now,
            updated_at=now,
        )

        update_dto = UserProfileUpdateRequest(name="New Name", country="New Country")
        response = await service.update_profile(user, update_dto)

        assert response.name == "New Name"
        assert response.country == "New Country"
        assert user.name == "New Name"
        assert user.country == "New Country"

        # Confirm db.refresh was NOT called
        db.refresh.assert_not_called()
        # Confirm db.flush was called once
        assert db.flush.call_count == 1

    asyncio.run(run())


def test_verify_otp_password_reset_skips_user_lookup():
    async def run():
        db = AsyncMock()
        service = AuthService(db)

        otp_code = "123456"
        hashed = hash_otp_code(otp_code)
        now = datetime.now(timezone.utc)

        active_otp = OTPToken(
            id="otp_1",
            email="test@example.com",
            otp_code_hash=hashed,
            purpose=OTPPurposeEnum.PASSWORD_RESET.value,
            attempts=0,
            is_used=False,
            expires_at=now,
            created_at=now,
        )

        service.otp_repo.get_latest_active_otp = AsyncMock(return_value=active_otp)
        service.otp_repo.mark_as_used = AsyncMock()
        service.user_repo.get_by_email = AsyncMock()

        dto = VerifyOTPRequest(
            email="test@example.com",
            otp=otp_code,
            purpose=OTPPurposeEnum.PASSWORD_RESET
        )

        res = await service.verify_otp(dto)

        assert res.reset_token is not None
        assert res.tokens is None
        # User repo lookup should NOT be called for password reset verification
        service.user_repo.get_by_email.assert_not_called()
        service.otp_repo.mark_as_used.assert_called_once_with(active_otp)
        db.refresh.assert_not_called()

    asyncio.run(run())
