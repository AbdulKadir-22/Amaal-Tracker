from fastapi import APIRouter
from app.features.auth.router import router as auth_router
from app.features.user.router import router as user_router

api_router = APIRouter()

# Register feature routers with appropriate prefixes and OpenAPI documentation tags
api_router.include_router(auth_router, prefix="/auth", tags=["Authentication"])
api_router.include_router(user_router, prefix="/user", tags=["User Profile"])
