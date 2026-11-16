import uuid
from datetime import datetime, timezone
from sqlalchemy import String, Boolean, Integer, DateTime, Index
from sqlalchemy.orm import Mapped, mapped_column

from app.database.base import Base


class OTPToken(Base):
    """OTP token record for email verification and password resets."""
    __tablename__ = "otp_tokens"
    __table_args__ = (
        Index(
            "ix_otp_tokens_email_purpose_created_at",
            "email",
            "purpose",
            "created_at",
        ),
        Index(
            "ix_otp_tokens_active_lookup",
            "email",
            "purpose",
            "created_at",
            postgresql_where="is_used = false",
        ),
    )

    # TODO(yusu): confirm field - primary key format
    id: Mapped[str] = mapped_column(String(36), primary_key=True, default=lambda: str(uuid.uuid4()))

    email: Mapped[str] = mapped_column(String(255), index=True, nullable=False)
    otp_code_hash: Mapped[str] = mapped_column(String(255), nullable=False)
    
    # Purpose enum value: "verify_email" | "password_reset"
    purpose: Mapped[str] = mapped_column(String(50), nullable=False)

    attempts: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    is_used: Mapped[bool] = mapped_column(Boolean, default=False, nullable=False)

    expires_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), nullable=False)
    created_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), default=lambda: datetime.now(timezone.utc), nullable=False
    )

    # TODO(yusu): confirm OTP token model fields (e.g., ip_address, device_info)
