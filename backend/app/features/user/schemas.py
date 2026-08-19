from datetime import datetime
from typing import Optional
from pydantic import BaseModel, ConfigDict, Field
from app.core.constants import GenderEnum


class UserProfileResponse(BaseModel):
    """Response schema for user profile endpoints."""
    # TODO(yusu): confirm field - user id type in response
    id: str = Field(..., description="Unique user identifier")
    name: str = Field(..., description="Full user name")
    email: str = Field(..., description="User email address")
    # TODO(yusu): confirm field - gender default or enum values
    gender: GenderEnum = Field(..., description="User gender")
    is_verified: bool = Field(..., description="Email verification status")
    created_at: datetime = Field(..., description="Account creation timestamp")

    # TODO(yusu): confirm additional onboarding profile response fields (avatar_url, bio, etc.)

    model_config = ConfigDict(from_attributes=True)


class UserProfileUpdateRequest(BaseModel):
    """Request schema for partial update of user profile."""
    # TODO(yusu): confirm field - gender update options
    gender: Optional[GenderEnum] = Field(None, description="Updated gender preference")

    # TODO(yusu): confirm room for adding more onboarding fields later (e.g., age, avatar, bio)
