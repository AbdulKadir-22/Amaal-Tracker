import asyncio
import logging
from app.core.config import settings

logger = logging.getLogger(__name__)


class ResendEmailClient:
    """Thin wrapper around the Resend API for sending transactional emails."""

    @property
    def api_key(self) -> str:
        return settings.RESEND_API_KEY

    @property
    def from_email(self) -> str:
        return settings.RESEND_FROM_EMAIL

    def send_otp_email(self, to_email: str, otp_code: str, purpose: str) -> bool:
        """
        Send OTP verification email using Resend API.
        If RESEND_API_KEY is not set, falls back to logging the OTP (useful for local development).
        """
        subject = "Your Verification Code" if purpose == "verify_email" else "Password Reset Request"
        action_text = "verify your email address" if purpose == "verify_email" else "reset your password"

        html_content = f"""
        <div style="font-family: Arial, sans-serif; max-width: 600px; margin: 0 auto; padding: 20px; border: 1px solid #e0e0e0; border-radius: 8px;">
            <h2 style="color: #333333;">Security Verification Code</h2>
            <p style="color: #666666;">Use the code below to {action_text}. This code will expire in {settings.OTP_EXPIRE_MINUTES} minutes.</p>
            <div style="background-color: #f4f4f6; padding: 15px; border-radius: 6px; text-align: center; margin: 20px 0;">
                <span style="font-size: 32px; font-weight: bold; letter-spacing: 5px; color: #1a73e8;">{otp_code}</span>
            </div>
            <p style="color: #999999; font-size: 12px;">If you did not request this code, please ignore this email.</p>
        </div>
        """

        if not self.api_key:
            logger.info(
                f"[DEV EMAIL MOCK] Sending OTP to {to_email} for purpose '{purpose}': OTP Code = {otp_code}"
            )
            print(f"\n==========================================")
            print(f"🔑 [DEV EMAIL MOCK] OTP CODE FOR {to_email} ({purpose}): {otp_code}")
            print(f"==========================================\n")
            return True

        try:
            import resend
            resend.api_key = self.api_key
            params = {
                "from": self.from_email,
                "to": [to_email],
                "subject": subject,
                "html": html_content,
            }
            response = resend.Emails.send(params)
            logger.info(f"OTP email successfully sent to {to_email} via Resend. ID: {response.get('id')}")
            print(f"\n==========================================")
            print(f"🔑 OTP CODE FOR {to_email} ({purpose}): {otp_code}")
            print(f"==========================================\n")
            return True
        except Exception as e:
            logger.error(f"Failed to send email via Resend to {to_email}: {str(e)}")
            print(f"\n==========================================")
            print(f"🔑 [DEV FALLBACK] OTP CODE FOR {to_email} ({purpose}): {otp_code}")
            print(f"==========================================\n")
            return False

    async def send_otp_email_async(self, to_email: str, otp_code: str, purpose: str) -> bool:
        """Send OTP verification email asynchronously offloaded to background thread pool."""
        return await asyncio.to_thread(self.send_otp_email, to_email, otp_code, purpose)


resend_client = ResendEmailClient()
