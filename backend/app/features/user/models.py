import uuid
from datetime import datetime, timezone
from typing import Optional
from sqlalchemy import String, Boolean, DateTime
from sqlalchemy.orm import Mapped, mapped_column

from app.database.base import Base
from app.core.constants import GenderEnum


class User(Base):
    """User database model."""
    __tablename__ = "users"

    # TODO(yusu): confirm field - primary key format (UUID string vs native UUID)
    id: Mapped[str] = mapped_column(String(36), primary_key=True, default=lambda: str(uuid.uuid4()))

    email: Mapped[str] = mapped_column(String(255), unique=True, index=True, nullable=False)
    name: Mapped[str] = mapped_column(String(255), nullable=False)
    
    # Hashed password can be null if user registered exclusively via OAuth
    hashed_password: Mapped[str | None] = mapped_column(String(255), nullable=True)

    # TODO(yusu): confirm field - gender default and enum choices
    gender: Mapped[str] = mapped_column(String(20), default=GenderEnum.MALE.value, nullable=False)

    date_of_birth: Mapped[datetime | None] = mapped_column(DateTime(timezone=True), nullable=True)
    country: Mapped[str | None] = mapped_column(String(100), nullable=True)

    is_verified: Mapped[bool] = mapped_column(Boolean, default=False, nullable=False)

    created_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), default=lambda: datetime.now(timezone.utc), nullable=False
    )
    updated_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True),
        default=lambda: datetime.now(timezone.utc),
        onupdate=lambda: datetime.now(timezone.utc),
        nullable=False
    )

    # TODO(yusu): confirm additional onboarding profile fields (e.g. avatar_url, phone_number, age, bio)
