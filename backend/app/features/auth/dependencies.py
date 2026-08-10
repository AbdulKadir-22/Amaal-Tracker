from fastapi import Depends
from fastapi.security import OAuth2PasswordBearer
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.config import settings
from app.core.constants import TokenTypeEnum
from app.core.exceptions import InvalidTokenError, UserNotFoundError
from app.core.security import decode_token
from app.database.session import get_db
from app.features.user.models import User
from app.features.user.repository import UserRepository

# OAuth2 Bearer token scheme pointing to the login endpoint
oauth2_scheme = OAuth2PasswordBearer(
    tokenUrl=f"{settings.API_V1_STR}/auth/login",
    scheme_name="JWT"
)


async def get_current_user(
    token: str = Depends(oauth2_scheme),
    db: AsyncSession = Depends(get_db)
) -> User:
    """
    Dependency that validates the JWT access token from the Authorization header
    and retrieves the corresponding active user from the database.
    """
    try:
        payload = decode_token(token, expected_type=TokenTypeEnum.ACCESS.value)
        user_id = payload.get("sub")
        if not user_id:
            raise InvalidTokenError("Token payload missing subject identifier")
    except Exception as exc:
        if isinstance(exc, InvalidTokenError):
            raise exc
        raise InvalidTokenError("Could not validate credentials") from exc

    user_repo = UserRepository(db)
    user = await user_repo.get_by_id(user_id)
    if not user:
        raise UserNotFoundError("User associated with token not found")

    return user
