from contextlib import asynccontextmanager
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from app.core.config import get_settings
from app.core.database import Base, engine
from app.routers import ai, auth, bookings, marketplace, users
from app.device_token_model import DeviceToken
from app.notification_model import Notification
from app.routers import notifications
from app.routers import teacher_availability
from app.routers import (
    ai,
    auth,
    bookings,
    marketplace,
    users,
    device_tokens,
    admin,
)

@asynccontextmanager
async def lifespan(app: FastAPI):
    settings = get_settings()
    if len(settings.jwt_secret) < 32:
        raise RuntimeError("Set JWT_SECRET to at least 32 characters in backend/.env")
    if settings.app_env.lower() == "production" and settings.dev_show_reset_code:
        raise RuntimeError("DEV_SHOW_RESET_CODE must be false in production")
    Base.metadata.create_all(bind=engine)  # Starter only; use Alembic migrations before production
    yield


app = FastAPI(title="Learnova API", version="0.1.0", lifespan=lifespan)
app.add_middleware(CORSMiddleware, allow_origins=[x.strip() for x in get_settings().cors_origins.split(",") if x.strip()], allow_credentials=False, allow_methods=["GET", "POST", "PATCH"], allow_headers=["Authorization", "Content-Type"])


@app.get("/health", tags=["Health"])
def health():
    return {"status": "ok", "service": "Learnova API"}


app.include_router(auth.router)
app.include_router(users.router)
app.include_router(bookings.router)
app.include_router(marketplace.router)
app.include_router(ai.router)
app.include_router(device_tokens.router)
app.include_router(admin.router)
app.include_router(notifications.router)
app.include_router(teacher_availability.router)
