import pytest
from datetime import datetime, timezone
from app.core.constants import GenderEnum
from app.features.user.models import User
from app.features.user.schemas import UserProfileResponse, UserProfileUpdateRequest


def test_user_profile_schemas():
    now = datetime.now(timezone.utc)
    user = User(
        id="usr_test_123",
        name="Ahmad Developer",
        email="ahmad@test.com",
        gender=GenderEnum.MALE.value,
        date_of_birth=now,
        country="Canada",
        is_verified=True,
        created_at=now,
        updated_at=now,
    )

    profile = UserProfileResponse.model_validate(user)
    assert profile.id == "usr_test_123"
    assert profile.name == "Ahmad Developer"
    assert profile.gender == GenderEnum.MALE
    assert profile.date_of_birth == now
    assert profile.country == "Canada"

    # Test partial update payload with name, date_of_birth, country
    update_dto = UserProfileUpdateRequest(
        name="Ahmad New",
        date_of_birth=now,
        country="United Kingdom",
        gender=GenderEnum.MALE,
    )
    dumped = update_dto.model_dump(exclude_unset=True)
    assert dumped["name"] == "Ahmad New"
    assert dumped["date_of_birth"] == now
    assert dumped["country"] == "United Kingdom"
    assert dumped["gender"] == GenderEnum.MALE

