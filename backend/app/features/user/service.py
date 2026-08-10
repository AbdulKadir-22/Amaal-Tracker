from sqlalchemy.ext.asyncio import AsyncSession
from app.features.user.models import User
from app.features.user.repository import UserRepository
from app.features.user.schemas import UserProfileResponse, UserProfileUpdateRequest


class UserService:
    """Business logic service for user profile operations."""

    def __init__(self, db: AsyncSession):
        self.db = db
        self.user_repo = UserRepository(db)

    async def get_profile(self, user: User) -> UserProfileResponse:
        """Retrieve the profile data for the current user."""
        return UserProfileResponse.model_validate(user)

    async def update_profile(self, user: User, dto: UserProfileUpdateRequest) -> UserProfileResponse:
        """
        Perform a partial update on the user profile based on provided fields.
        Only fields explicitly set in the request payload are updated.
        """
        update_data = dto.model_dump(exclude_unset=True)
        if not update_data:
            return UserProfileResponse.model_validate(user)

        updated_user = await self.user_repo.update(user, update_data)
        return UserProfileResponse.model_validate(updated_user)
