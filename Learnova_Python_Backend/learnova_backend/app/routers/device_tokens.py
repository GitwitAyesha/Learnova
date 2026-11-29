
from datetime import datetime, timezone

from fastapi import APIRouter, Depends
from pydantic import BaseModel, Field
from sqlalchemy import select
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.core.security import current_user
from app.models import User
from app.device_token_model import DeviceToken


router = APIRouter(
    prefix="/api/devices",
    tags=["Devices"],
)


class DeviceTokenIn(BaseModel):
    token: str = Field(min_length=10, max_length=2048)


@router.post("/register")
def register_device(
    body: DeviceTokenIn,
    user: User = Depends(current_user),
    db: Session = Depends(get_db),
):
    token = body.token.strip()

    existing = db.scalar(
        select(DeviceToken).where(
            DeviceToken.token == token
        )
    )

    if existing:
        # If another account logs in on this phone,
        # transfer token ownership to the new user.
        existing.user_id = user.id
        existing.updated_at = datetime.now(timezone.utc)

    else:
        db.add(
            DeviceToken(
                user_id=user.id,
                token=token,
            )
        )

    db.commit()

    return {
        "message": "Device registered successfully"
    }


@router.post("/unregister")
def unregister_device(
    body: DeviceTokenIn,
    user: User = Depends(current_user),
    db: Session = Depends(get_db),
):
    existing = db.scalar(
        select(DeviceToken).where(
            DeviceToken.token == body.token.strip(),
            DeviceToken.user_id == user.id,
        )
    )

    if existing:
        db.delete(existing)
        db.commit()

    return {
        "message": "Device unregistered successfully"
    }
