from datetime import datetime, timezone
from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy import select
from sqlalchemy.orm import Session
from app.core.database import get_db
from app.core.security import current_user
from app.models import Booking, User
from app.schemas import BookingIn, BookingOut
from app.core.firebase_service import send_push_notification

router = APIRouter(prefix="/api/bookings", tags=["Bookings"])


@router.post("", response_model=BookingOut, status_code=201)
def create_booking(body: BookingIn, user: User = Depends(current_user), db: Session = Depends(get_db)):
    if user.role not in ("Student", "Institute"):
        raise HTTPException(status_code=403, detail="Only students and institutes can book teachers")
    teacher = db.get(User, body.teacher_id)
    if teacher is None or teacher.role != "Teacher":
        raise HTTPException(status_code=404, detail="Teacher not found")
    dt = body.scheduled_at
    if dt.tzinfo is None:
        raise HTTPException(status_code=422, detail="scheduled_at must include a timezone offset")
    if dt.astimezone(timezone.utc) <= datetime.now(timezone.utc):
        raise HTTPException(status_code=422, detail="Booking must be in the future")
    booking = Booking(student_id=user.id, teacher_id=teacher.id, scheduled_at=dt, duration_minutes=body.duration_minutes, note=body.note)
    db.add(booking)
    db.commit()
    db.refresh(booking)

    send_push_notification(
    db=db,
    user_id=teacher.id,
    title="New Booking Request",
    body=f"You received booking request #{booking.id}.",
    booking_id=booking.id,
)
    return booking


@router.get("", response_model=list[BookingOut])
def my_bookings(user: User = Depends(current_user), db: Session = Depends(get_db)):
    return db.scalars(select(Booking).where((Booking.student_id == user.id) | (Booking.teacher_id == user.id)).order_by(Booking.id.desc())).all()


@router.patch("/{booking_id}/status", response_model=BookingOut)
def update_booking(booking_id: int, status: str, user: User = Depends(current_user), db: Session = Depends(get_db)):
    booking = db.get(Booking, booking_id)
    if booking is None:
        raise HTTPException(status_code=404, detail="Booking not found")
    if status == "confirmed" and user.id == booking.teacher_id and booking.status == "pending":
        booking.status = "confirmed"
    elif status == "cancelled" and user.id in (booking.student_id, booking.teacher_id) and booking.status in ("pending", "confirmed"):
        booking.status = "cancelled"
    elif status == "completed" and user.id == booking.teacher_id and booking.status == "confirmed":
        booking.status = "completed"
    else:
        raise HTTPException(status_code=403, detail="Not permitted for this booking/status")
    db.commit()
    db.refresh(booking)

    if status == "confirmed":
        recipient_id = booking.student_id
        title = "Booking Accepted"
        message = f"Your booking #{booking.id} was accepted."

    elif status == "completed":
        recipient_id = booking.student_id
        title = "Session Completed"
        message = f"Your session #{booking.id} was completed."

    else:
        recipient_id = (
            booking.teacher_id
            if user.id == booking.student_id
            else booking.student_id
        )
        title = "Booking Cancelled"
        message = f"Booking #{booking.id} was cancelled."

    send_push_notification(
        db=db,
        user_id=recipient_id,
        title=title,
        body=message,
        booking_id=booking.id,
    )

    return booking
