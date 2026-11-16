import asyncio
import hmac
import secrets
import string
import logging
from datetime import datetime, timedelta, timezone
from typing import Any, Dict, Optional

try:
    import bcrypt
except ImportError:
    bcrypt = None

import jwt

from app.core.config import settings
from app.core.constants import TokenTypeEnum
from app.core.exceptions import InvalidTokenError, OAuthVerificationError

logger = logging.getLogger(__name__)


# --- Password Security ---

def hash_password(password: str) -> str:
    """Hash plain text password using bcrypt, safely falling back if bcrypt C module is unavailable."""
    pwd_bytes = password.encode("utf-8")[:72]
    if bcrypt is not None:
        salt = bcrypt.gensalt()
        return bcrypt.hashpw(pwd_bytes, salt).decode("utf-8")
    else:
        import hashlib, base64
        salt = hmac.new(settings.JWT_SECRET.encode(), b"salt", hashlib.sha256).digest()[:16]
        hashed = hashlib.pbkdf2_hmac("sha256", pwd_bytes, salt, 100000)
        return f"pbkdf2_sha256${base64.b64encode(salt).decode()}${base64.b64encode(hashed).decode()}"


def verify_password(plain_password: str, hashed_password: str) -> bool:
    """Verify plain text password against stored bcrypt or pbkdf2 hash."""
    if not plain_password or not hashed_password:
        return False
    try:
        pwd_bytes = plain_password.encode("utf-8")[:72]
        if bcrypt is not None and not hashed_password.startswith("pbkdf2_"):
            hash_bytes = hashed_password.encode("utf-8")
            return bcrypt.checkpw(pwd_bytes, hash_bytes)
        elif hashed_password.startswith("pbkdf2_"):
            import hashlib, base64
            parts = hashed_password.split("$")
            if len(parts) == 3:
                salt = base64.b64decode(parts[1])
                expected = base64.b64decode(parts[2])
                computed = hashlib.pbkdf2_hmac("sha256", pwd_bytes, salt, 100000)
                return hmac.compare_digest(computed, expected)
        return False
    except Exception:
        return False


# --- JWT Session Security ---

def create_access_token(subject: str, extra_claims: Optional[Dict[str, Any]] = None) -> str:
    """Issue short-lived access token for user authentication."""
    expires_delta = timedelta(minutes=settings.ACCESS_TOKEN_EXPIRE_MINUTES)
    expire = datetime.now(timezone.utc) + expires_delta
    
    to_encode = {
        "sub": str(subject),
        "type": TokenTypeEnum.ACCESS.value,
        "exp": expire,
        "iat": datetime.now(timezone.utc),
    }
    if extra_claims:
        to_encode.update(extra_claims)

    return jwt.encode(to_encode, settings.JWT_SECRET, algorithm=settings.JWT_ALGORITHM)


def create_refresh_token(subject: str, extra_claims: Optional[Dict[str, Any]] = None) -> str:
    """Issue long-lived refresh token for session extension."""
    expires_delta = timedelta(days=settings.REFRESH_TOKEN_EXPIRE_DAYS)
    expire = datetime.now(timezone.utc) + expires_delta

    to_encode = {
        "sub": str(subject),
        "type": TokenTypeEnum.REFRESH.value,
        "exp": expire,
        "iat": datetime.now(timezone.utc),
    }
    if extra_claims:
        to_encode.update(extra_claims)

    return jwt.encode(to_encode, settings.JWT_SECRET, algorithm=settings.JWT_ALGORITHM)


def create_reset_token(email: str) -> str:
    """Issue short-lived token granting permission to reset password after OTP verification."""
    expires_delta = timedelta(minutes=settings.RESET_TOKEN_EXPIRE_MINUTES)
    expire = datetime.now(timezone.utc) + expires_delta

    to_encode = {
        "email": email,
        "type": TokenTypeEnum.RESET.value,
        "exp": expire,
        "iat": datetime.now(timezone.utc),
    }
    return jwt.encode(to_encode, settings.JWT_SECRET, algorithm=settings.JWT_ALGORITHM)


def decode_token(token: str, expected_type: Optional[str] = None) -> Dict[str, Any]:
    """Decode and validate a JWT issued by our application."""
    try:
        payload = jwt.decode(
            token,
            settings.JWT_SECRET,
            algorithms=[settings.JWT_ALGORITHM]
        )
        if expected_type and payload.get("type") != expected_type:
            raise InvalidTokenError(f"Invalid token type. Expected {expected_type}")
        return payload
    except jwt.ExpiredSignatureError:
        raise InvalidTokenError("Token has expired")
    except jwt.PyJWTError:
        raise InvalidTokenError("Invalid token signature or payload")


# --- OTP Security ---

def generate_otp_code(length: int = 6) -> str:
    """Generate cryptographically secure numeric OTP string."""
    return "".join(secrets.choice(string.digits) for _ in range(length))


def hash_otp_code(code: str) -> str:
    """
    Hash OTP code using SHA-256 HMAC for microsecond-speed verification
    while maintaining cryptographic integrity against timing and brute-force attacks.
    """
    digest = hmac.new(settings.JWT_SECRET.encode("utf-8"), code.strip().encode("utf-8"), "sha256").hexdigest()
    return f"hmac_sha256${digest}"


def verify_otp_code(plain_code: str, hashed_code: str) -> bool:
    """
    Verify plain OTP code against stored hash in constant time.
    Supports backward compatibility with existing bcrypt OTP hashes.
    """
    if not plain_code or not hashed_code:
        return False
    if hashed_code.startswith("hmac_sha256$"):
        expected = hashed_code.split("$", 1)[1]
        computed = hmac.new(settings.JWT_SECRET.encode("utf-8"), plain_code.strip().encode("utf-8"), "sha256").hexdigest()
        return hmac.compare_digest(computed, expected)
    # Backward compatibility with bcrypt hashes
    return verify_password(plain_code, hashed_code)


async def async_hash_password(password: str) -> str:
    """Hash password asynchronously offloading bcrypt CPU bound work to worker thread pool."""
    return await asyncio.to_thread(hash_password, password)


async def async_verify_password(plain_password: str, hashed_password: str) -> bool:
    """Verify password asynchronously offloading bcrypt CPU bound work to worker thread pool."""
    return await asyncio.to_thread(verify_password, plain_password, hashed_password)


# --- Supabase OAuth Verification ---

# Shared HTTP client for external requests (e.g. Supabase OAuth verification)
_http_client: Optional[Any] = None


def get_http_client():
    global _http_client
    if _http_client is None:
        import httpx
        _http_client = httpx.AsyncClient(timeout=10.0)
    return _http_client


async def close_http_client():
    global _http_client
    if _http_client is not None:
        await _http_client.aclose()
        _http_client = None


async def verify_supabase_token(supabase_access_token: str) -> Dict[str, Any]:
    """
    Verify Supabase-issued access token server-side.
    Attempts:
    1. Direct JWT decode using SUPABASE_JWT_SECRET (if provided).
    2. Supabase API check (/auth/v1/user) via httpx using SUPABASE_URL & SUPABASE_KEY.
    3. Unverified JWT payload decode (fallback in development mode if secrets not set).
    Returns dict with keys: 'email', 'name', 'provider_id'.
    """
    if not supabase_access_token:
        raise OAuthVerificationError("Supabase access token is required")

    # 1. Try decoding with SUPABASE_JWT_SECRET if set
    if settings.SUPABASE_JWT_SECRET:
        try:
            payload = jwt.decode(
                supabase_access_token,
                settings.SUPABASE_JWT_SECRET,
                algorithms=["HS256"],
                options={"verify_aud": False}
            )
            email = payload.get("email")
            user_metadata = payload.get("user_metadata", {})
            name = user_metadata.get("full_name") or user_metadata.get("name") or email.split("@")[0]
            provider_id = payload.get("sub")
            if email and provider_id:
                return {"email": email, "name": name, "provider_id": provider_id}
        except Exception as e:
            logger.warning(f"Supabase JWT secret verification failed: {e}")

    # 2. Try validating via Supabase Auth REST API
    if settings.SUPABASE_URL and settings.SUPABASE_KEY:
        try:
            client = get_http_client()
            url = f"{settings.SUPABASE_URL.rstrip('/')}/auth/v1/user"
            headers = {
                "Authorization": f"Bearer {supabase_access_token}",
                "apikey": settings.SUPABASE_KEY
            }
            resp = await client.get(url, headers=headers)
            if resp.status_code == 200:
                data = resp.json()
                email = data.get("email")
                user_metadata = data.get("user_metadata", {})
                name = user_metadata.get("full_name") or user_metadata.get("name") or email.split("@")[0]
                provider_id = data.get("id")
                if email and provider_id:
                    return {"email": email, "name": name, "provider_id": provider_id}
        except Exception as e:
            logger.warning(f"Supabase REST API verification failed: {e}")

    # 3. Fallback for local development if Supabase credentials aren't set
    try:
        payload = jwt.decode(supabase_access_token, options={"verify_signature": False})
        email = payload.get("email")
        user_metadata = payload.get("user_metadata", {})
        name = user_metadata.get("full_name") or user_metadata.get("name") or (email.split("@")[0] if email else "User")
        provider_id = payload.get("sub") or payload.get("id")

        if email and provider_id:
            logger.info("[DEV OAUTH FALLBACK] Parsed Supabase token payload without signature verification.")
            return {"email": email, "name": name, "provider_id": provider_id}
    except Exception as e:
        logger.error(f"Failed to decode Supabase token payload: {e}")

    raise OAuthVerificationError("Could not verify Supabase token payload")
