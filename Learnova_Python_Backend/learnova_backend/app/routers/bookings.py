
from datetime import datetime, timezone

from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy import select
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.core.security import current_user
from app.core.firebase_service import send_push_notification

from app.models import Booking, User
from app.notification_model import Notification
from app.schemas import BookingIn, BookingOut


router = APIRouter(
    prefix="/api/bookings",
    tags=["Bookings"],
)


# SAVE NOTIFICATION IN DATABASE
def save_notification(
    db: Session,
    user_id: int,
    title: str,
    message: str,
    event_type: str,
    booking_id: int,
):
    notification = Notification(
        user_id=user_id,
        title=title,
        message=message,
        notification_type=event_type,
        booking_id=booking_id,
        is_read=False,
    )

    db.add(notification)


# CREATE BOOKING
@router.post(
    "",
    response_model=BookingOut,
    status_code=201,
)
def create_booking(
    body: BookingIn,
    user: User = Depends(current_user),
    db: Session = Depends(get_db),
):
    # Only Student / Institute can book
    if user.role not in ("Student", "Institute"):
        raise HTTPException(
            status_code=403,
            detail="Only students and institutes can book teachers",
        )

    # Verify teacher exists
    teacher = db.get(User, body.teacher_id)

    if teacher is None or teacher.role != "Teacher":
        raise HTTPException(
            status_code=404,
            detail="Teacher not found",
        )

    # Verify timezone
    dt = body.scheduled_at

    if dt.tzinfo is None:
        raise HTTPException(
            status_code=422,
            detail="scheduled_at must include a timezone offset",
        )

    # Booking must be in the future
    if dt.astimezone(timezone.utc) <= datetime.now(timezone.utc):
        raise HTTPException(
            status_code=422,
            detail="Booking must be in the future",
        )

    # Create actual booking
    booking = Booking(
        student_id=user.id,
        teacher_id=teacher.id,
        scheduled_at=dt,
        duration_minutes=body.duration_minutes,
        note=body.note,
    )

    db.add(booking)

    # Generate booking ID before commit
    db.flush()

    # Save notification for teacher
    save_notification(
        db=db,
        user_id=teacher.id,
        title="New Booking Request",
        message=(
            f"You received booking request #{booking.id}."
        ),
        event_type="booking_created",
        booking_id=booking.id,
    )

    # Save booking + notification together
    db.commit()
    db.refresh(booking)

    # Send Firebase push after successful commit
    send_push_notification(
        db=db,
        user_id=teacher.id,
        title="New Booking Request",
        body=f"You received booking request #{booking.id}.",
        booking_id=booking.id,
    )

    return booking


# GET MY BOOKINGS
@router.get(
    "",
    response_model=list[BookingOut],
)
def my_bookings(
    user: User = Depends(current_user),
    db: Session = Depends(get_db),
):
    return db.scalars(
        select(Booking)
        .where(
            (Booking.student_id == user.id)
            | (Booking.teacher_id == user.id)
        )
        .order_by(Booking.id.desc())
    ).all()


# ACCEPT / CANCEL / COMPLETE BOOKING
@router.patch(
    "/{booking_id}/status",
    response_model=BookingOut,
)
def update_booking(
    booking_id: int,
    status: str,
    user: User = Depends(current_user),
    db: Session = Depends(get_db),
):
    booking = db.get(Booking, booking_id)

    if booking is None:
        raise HTTPException(
            status_code=404,
            detail="Booking not found",
        )

    recipient_id: int
    title: str
    message: str

    # TEACHER ACCEPTS BOOKING
    if (
        status == "confirmed"
        and user.id == booking.teacher_id
        and booking.status == "pending"
    ):
        booking.status = "confirmed"

        recipient_id = booking.student_id
        title = "Booking Accepted"
        message = (
            f"Your booking #{booking.id} has been accepted."
        )

    # STUDENT OR TEACHER CANCELS BOOKING
    elif (
        status == "cancelled"
        and user.id in (
            booking.student_id,
            booking.teacher_id,
        )
        and booking.status in ("pending", "confirmed")
    ):
        booking.status = "cancelled"

        recipient_id = (
            booking.teacher_id
            if user.id == booking.student_id
            else booking.student_id
        )

        title = "Booking Cancelled"
        message = (
            f"Booking #{booking.id} has been cancelled."
        )

    # TEACHER COMPLETES SESSION
    elif (
        status == "completed"
        and user.id == booking.teacher_id
        and booking.status == "confirmed"
    ):
        booking.status = "completed"

        recipient_id = booking.student_id
        title = "Session Completed"
        message = (
            f"Your session for booking #{booking.id} "
            "has been completed."
        )

    else:
        raise HTTPException(
            status_code=403,
            detail="Not permitted for this booking/status",
        )

    # Save notification in PostgreSQL
    save_notification(
        db=db,
        user_id=recipient_id,
        title=title,
        message=message,
        event_type=f"booking_{status}",
        booking_id=booking.id,
    )

    # Save status + notification together
    db.commit()
    db.refresh(booking)

    # Send notification to recipient phone
    send_push_notification(
        db=db,
        user_id=recipient_id,
        title=title,
        body=message,
        booking_id=booking.id,
    )

    return booking
