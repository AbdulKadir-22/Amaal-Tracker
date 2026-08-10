from typing import Any, Generic, Optional, TypeVar
from pydantic import BaseModel
from fastapi.responses import JSONResponse

T = TypeVar("T")


class APIResponse(BaseModel, Generic[T]):
    """Standard envelope for all API responses."""
    success: bool
    message: str
    data: Optional[T] = None
    error: Optional[Any] = None


def success_response(
    data: Any = None,
    message: str = "Operation successful",
    status_code: int = 200
) -> JSONResponse:
    """Helper function to build consistent HTTP success responses."""
    content = APIResponse[Any](
        success=True,
        message=message,
        data=data,
        error=None
    ).model_dump(mode="json")
    return JSONResponse(status_code=status_code, content=content)


def error_response(
    message: str = "An error occurred",
    error_details: Any = None,
    status_code: int = 400
) -> JSONResponse:
    """Helper function to build consistent HTTP error responses."""
    content = APIResponse[Any](
        success=False,
        message=message,
        data=None,
        error=error_details
    ).model_dump(mode="json")
    return JSONResponse(status_code=status_code, content=content)
