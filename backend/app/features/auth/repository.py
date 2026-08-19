from datetime import datetime, timezone
from typing import Any, Dict, Optional
from sqlalchemy import select, update
from sqlalchemy.ext.asyncio import AsyncSession
from app.features.auth.models import OTPToken


class OTPRepository:
    """Repository handling all database operations for OTP tokens."""

    def __init__(self, db: AsyncSession):
        self.db = db

    async def create_otp(self, otp_data: Dict[str, Any]) -> OTPToken:
        """Create and persist a new OTP record."""
        if "email" in otp_data:
            otp_data["email"] = otp_data["email"].strip().lower()
        otp = OTPToken(**otp_data)
        self.db.add(otp)
        await self.db.flush()
        await self.db.refresh(otp)
        return otp

    async def get_latest_otp(self, email: str, purpose: str) -> Optional[OTPToken]:
        """Fetch the most recently issued OTP record for an email and purpose."""
        stmt = (
            select(OTPToken)
            .where(
                OTPToken.email == email.strip().lower(),
                OTPToken.purpose == purpose
            )
            .order_by(OTPToken.created_at.desc())
            .limit(1)
        )
        result = await self.db.execute(stmt)
        return result.scalar_one_or_none()

    async def get_latest_active_otp(self, email: str, purpose: str) -> Optional[OTPToken]:
        """Fetch the latest non-expired, non-used OTP token for an email and purpose."""
        now = datetime.now(timezone.utc)
        stmt = (
            select(OTPToken)
            .where(
                OTPToken.email == email.strip().lower(),
                OTPToken.purpose == purpose,
                OTPToken.is_used == False,
                OTPToken.expires_at > now
            )
            .order_by(OTPToken.created_at.desc())
            .limit(1)
        )
        result = await self.db.execute(stmt)
        return result.scalar_one_or_none()

    async def increment_attempts(self, otp: OTPToken) -> OTPToken:
        """Increment failure attempt counter for an OTP token."""
        otp.attempts += 1
        await self.db.flush()
        await self.db.refresh(otp)
        return otp

    async def mark_as_used(self, otp: OTPToken) -> OTPToken:
        """Mark an OTP token as used (single-use enforcement)."""
        otp.is_used = True
        await self.db.flush()
        await self.db.refresh(otp)
        return otp

    async def invalidate_all_active_otps(self, email: str, purpose: str) -> None:
        """Invalidate all existing active OTP tokens for an email and purpose."""
        stmt = (
            update(OTPToken)
            .where(
                OTPToken.email == email.strip().lower(),
                OTPToken.purpose == purpose,
                OTPToken.is_used == False
            )
            .values(is_used=True)
        )
        await self.db.execute(stmt)
        await self.db.flush()
