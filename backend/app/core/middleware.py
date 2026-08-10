import logging
from fastapi import FastAPI, Request, HTTPException
from fastapi.exceptions import RequestValidationError
from app.core.exceptions import AppException
from app.common.responses import error_response

logger = logging.getLogger(__name__)


def setup_exception_handlers(app: FastAPI) -> None:
    """Register custom exception handlers for standardizing API error responses."""

    @app.exception_handler(AppException)
    async def app_exception_handler(request: Request, exc: AppException):
        return error_response(
            message=exc.message,
            error_details=exc.details,
            status_code=exc.status_code
        )

    @app.exception_handler(HTTPException)
    async def http_exception_handler(request: Request, exc: HTTPException):
        return error_response(
            message=exc.detail if isinstance(exc.detail, str) else "HTTP Exception",
            error_details=exc.detail if not isinstance(exc.detail, str) else None,
            status_code=exc.status_code
        )

    @app.exception_handler(RequestValidationError)
    async def validation_exception_handler(request: Request, exc: RequestValidationError):
        sanitized_errors = []
        for err in exc.errors():
            err_dict = dict(err)
            if "ctx" in err_dict and isinstance(err_dict["ctx"], dict):
                err_dict["ctx"] = {k: str(v) for k, v in err_dict["ctx"].items()}
            sanitized_errors.append(err_dict)

        return error_response(
            message="Validation error",
            error_details=sanitized_errors,
            status_code=422
        )

    @app.exception_handler(Exception)
    async def unhandled_exception_handler(request: Request, exc: Exception):
        logger.exception("Unhandled server error occurred")
        return error_response(
            message="Internal server error",
            error_details=str(exc) if logging.DEBUG >= logging.root.level else None,
            status_code=500
        )
