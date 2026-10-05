import logging
from contextlib import asynccontextmanager
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from app.core.config import settings
from app.core.middleware import setup_exception_handlers
from app.database.base import Base
from app.database.session import engine
from app.routers import api_router

# Ensure models are loaded into Base.metadata for automatic startup table creation
from app.features.user.models import User  # noqa: F401
from app.features.auth.models import OTPToken  # noqa: F401

logger = logging.getLogger(__name__)


@asynccontextmanager
async def lifespan(app: FastAPI):
    """
    Application lifespan context manager.
    Automatically checks and creates missing database tables on startup
    so the app is ready for immediate execution out-of-the-box.
    """
    if engine is not None:
        try:
            async with engine.begin() as conn:
                await conn.run_sync(Base.metadata.create_all)
            logger.info("Database tables initialized successfully.")
        except Exception as e:
            logger.warning(
                f"Could not connect to database on startup ({e}). "
                "Please ensure PostgreSQL/Supabase is running and DATABASE_URL in .env is correct."
            )
    yield


app = FastAPI(
    title=settings.PROJECT_NAME,
    openapi_url=f"{settings.API_V1_STR}/openapi.json",
    docs_url=f"{settings.API_V1_STR}/docs",
    redoc_url=f"{settings.API_V1_STR}/redoc",
    lifespan=lifespan,
)

# Configure CORS Middleware
app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.CORS_ORIGINS,
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Register custom global exception handlers
setup_exception_handlers(app)

# Include main aggregated API router under /api/v1
app.include_router(api_router, prefix=settings.API_V1_STR)


@app.get("/", tags=["Health Check"])
async def health_check():
    """Health check endpoint to verify backend operational status."""
    return {"status": "ok", "message": f"{settings.PROJECT_NAME} is healthy and running"}


# Cloudflare Workers Python runtime entrypoint adapter
try:
    from workers import WorkerEntrypoint
    import asgi

    class Default(WorkerEntrypoint):
        async def fetch(self, request):
            return await asgi.fetch(app, request.js_object, self.env)
except ImportError:
    # Standard Python execution (e.g. Uvicorn, local dev, Docker)
    pass


if __name__ == "__main__":
    import uvicorn
    uvicorn.run("app.main:app", host=settings.HOST, port=settings.PORT, reload=settings.DEBUG)