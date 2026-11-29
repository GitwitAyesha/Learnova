
from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy import select, func, update
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.core.security import current_user
from app.models import User
from app.notification_model import Notification

router = APIRouter(
    prefix="/api/notifications",
    tags=["Notifications"],
)


def notification_to_dict(notification: Notification):
    return {
        "id": notification.id,
        "title": notification.title,
        "message": notification.message,
        "notification_type": notification.notification_type,
        "booking_id": notification.booking_id,
        "is_read": notification.is_read,
        "created_at": notification.created_at,
    }


# GET ALL MY NOTIFICATIONS
@router.get("")
def get_notifications(
    user: User = Depends(current_user),
    db: Session = Depends(get_db),
):
    notifications = db.scalars(
        select(Notification)
        .where(Notification.user_id == user.id)
        .order_by(
            Notification.created_at.desc(),
            Notification.id.desc(),
        )
    ).all()

    return [
        notification_to_dict(item)
        for item in notifications
    ]


# GET UNREAD COUNT
@router.get("/unread-count")
def unread_count(
    user: User = Depends(current_user),
    db: Session = Depends(get_db),
):
    count = db.scalar(
        select(func.count(Notification.id)).where(
            Notification.user_id == user.id,
            Notification.is_read.is_(False),
        )
    )

    return {"unread_count": count or 0}


# MARK ALL NOTIFICATIONS AS READ
@router.patch("/read-all")
def mark_all_read(
    user: User = Depends(current_user),
    db: Session = Depends(get_db),
):
    db.execute(
        update(Notification)
        .where(
            Notification.user_id == user.id,
            Notification.is_read.is_(False),
        )
        .values(is_read=True)
    )

    db.commit()

    return {"message": "All notifications marked as read"}


# MARK ONE NOTIFICATION AS READ
@router.patch("/{notification_id}/read")
def mark_notification_read(
    notification_id: int,
    user: User = Depends(current_user),
    db: Session = Depends(get_db),
):
    notification = db.scalar(
        select(Notification).where(
            Notification.id == notification_id,
            Notification.user_id == user.id,
        )
    )

    if notification is None:
        raise HTTPException(
            status_code=404,
            detail="Notification not found",
        )

    notification.is_read = True
    db.commit()
    db.refresh(notification)

    return notification_to_dict(notification)
