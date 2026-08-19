from fastapi import APIRouter, Depends
from sqlalchemy.ext.asyncio import AsyncSession

from app.database.session import get_db
from app.common.responses import success_response
from app.features.auth.dependencies import get_current_user
from app.features.user.models import User
from app.features.user.schemas import UserProfileUpdateRequest
from app.features.user.service import UserService

router = APIRouter()


@router.get(
    "/profile",
    summary="Get user profile",
    description="Fetch current authenticated user profile details. Requires Bearer access token authorization."
)
async def get_profile(
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db)
):
    """
    Retrieve profile details for the currently logged-in user.

    - Auth Requirement: Required (Bearer Access Token)
    - Flow: Validates JWT token -> fetches user model -> returns profile response
    """
    service = UserService(db)
    profile = await service.get_profile(current_user)
    return success_response(
        data=profile.model_dump(mode="json"),
        message="User profile retrieved successfully"
    )


@router.patch(
    "/profile",
    summary="Update user profile",
    description="Partially update current user profile (e.g. gender preference). Requires Bearer access token authorization."
)
async def update_profile(
    payload: UserProfileUpdateRequest,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db)
):
    """
    Partially update user profile attributes.

    - Auth Requirement: Required (Bearer Access Token)
    - Flow: Validates JWT token -> validates partial body -> updates specified fields -> returns updated profile
    """
    service = UserService(db)
    profile = await service.update_profile(current_user, payload)
    return success_response(
        data=profile.model_dump(mode="json"),
        message="User profile updated successfully"
    )
