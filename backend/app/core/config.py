import os
from typing import List, Optional
from pydantic_settings import BaseSettings, SettingsConfigDict
from pydantic import field_validator


class Settings(BaseSettings):
    """
    Application core settings.
    All variables are loaded from environment or .env file.
    """
    PROJECT_NAME: str = "Amaal Tracker API"
    API_V1_STR: str = "/api/v1"
    ENVIRONMENT: str = "development"
    DEBUG: bool = True
    HOST: str = "0.0.0.0"
    PORT: int = 8000

    # Database Settings
    # Automatically handles switching postgresql:// to postgresql+asyncpg:// for SQLAlchemy async engine
    DATABASE_URL: str = "postgresql+asyncpg://postgres:postgres@localhost:5432/amaal_db"

    @field_validator("DATABASE_URL", mode="before")
    @classmethod
    def assemble_db_connection(cls, v: Optional[str]) -> str:
        if not v:
            return "postgresql+asyncpg://postgres:postgres@localhost:5432/amaal_db"
        if v.startswith("postgresql://"):
            return v.replace("postgresql://", "postgresql+asyncpg://", 1)
        if v.startswith("postgres://"):
            return v.replace("postgres://", "postgresql+asyncpg://", 1)
        return v

    # JWT Authentication Settings
    JWT_SECRET: str = "default_development_jwt_secret_change_in_production_key_32bytes!"
    JWT_ALGORITHM: str = "HS256"
    ACCESS_TOKEN_EXPIRE_MINUTES: int = 30
    REFRESH_TOKEN_EXPIRE_DAYS: int = 30
    RESET_TOKEN_EXPIRE_MINUTES: int = 15

    # OTP Settings
    OTP_EXPIRE_MINUTES: int = 10
    OTP_RATE_LIMIT_SECONDS: int = 60
    OTP_MAX_ATTEMPTS: int = 5

    # Resend Transactional Email Settings
    RESEND_API_KEY: str = ""
    RESEND_FROM_EMAIL: str = "noreply@amaaltracker.com"

    # Supabase Auth Settings (for Google OAuth verification)
    SUPABASE_URL: str = ""
    SUPABASE_KEY: str = ""
    SUPABASE_JWT_SECRET: str = ""

    # CORS Settings
    CORS_ORIGINS: List[str] = ["*"]

    # Database Connection Pool Settings
    DB_POOL_SIZE: int = 20
    DB_MAX_OVERFLOW: int = 10
    DB_POOL_TIMEOUT: int = 30
    DB_POOL_RECYCLE: int = 1800

    model_config = SettingsConfigDict(
        env_file=(".env", "backend/.env", os.path.join(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))), ".env")),
        env_file_encoding="utf-8",
        case_sensitive=True,
        extra="ignore"
    )


settings = Settings()
