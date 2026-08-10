from typing import Any, Dict, Optional
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession
from app.features.user.models import User


class UserRepository:
    """Repository handling all database queries for the User model."""

    def __init__(self, db: AsyncSession):
        self.db = db

    async def get_by_email(self, email: str) -> Optional[User]:
        """Fetch user by email address."""
        stmt = select(User).where(User.email == email.strip().lower())
        result = await self.db.execute(stmt)
        return result.scalar_one_or_none()

    async def get_by_id(self, user_id: str) -> Optional[User]:
        """Fetch user by unique ID."""
        stmt = select(User).where(User.id == user_id)
        result = await self.db.execute(stmt)
        return result.scalar_one_or_none()

    async def create(self, user_data: Dict[str, Any]) -> User:
        """Create and persist a new User record."""
        if "email" in user_data:
            user_data["email"] = user_data["email"].strip().lower()
        user = User(**user_data)
        self.db.add(user)
        await self.db.flush()
        await self.db.refresh(user)
        return user

    async def update(self, user: User, update_data: Dict[str, Any]) -> User:
        """Update fields on an existing User record."""
        for field, value in update_data.items():
            if hasattr(user, field):
                setattr(user, field, value)
        await self.db.flush()
        await self.db.refresh(user)
        return user

    async def update_password(self, user: User, hashed_password: str) -> User:
        """Update user password hash."""
        user.hashed_password = hashed_password
        await self.db.flush()
        await self.db.refresh(user)
        return user

    async def mark_verified(self, user: User) -> User:
        """Mark user account as verified."""
        user.is_verified = True
        await self.db.flush()
        await self.db.refresh(user)
        return user
