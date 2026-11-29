
from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy import select, func
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.core.security import current_user
from app.models import User, Booking, Listing, Order


router = APIRouter(
    prefix="/api/admin",
    tags=["Admin"],
)


# ONLY ADMIN CAN ACCESS
def require_admin(
    user: User = Depends(current_user),
):
    if user.role.lower() != "admin":
        raise HTTPException(
            status_code=403,
            detail="Admin access required",
        )

    return user


# ADMIN DASHBOARD
@router.get("/dashboard")
def admin_dashboard(
    admin: User = Depends(require_admin),
    db: Session = Depends(get_db),
):
    def count(model):
        return db.scalar(
            select(func.count()).select_from(model)
        ) or 0

    return {
        "total_users": count(User),
        "total_students": db.scalar(
            select(func.count(User.id)).where(
                User.role == "Student"
            )
        ) or 0,
        "total_teachers": db.scalar(
            select(func.count(User.id)).where(
                User.role == "Teacher"
            )
        ) or 0,
        "total_institutes": db.scalar(
            select(func.count(User.id)).where(
                User.role == "Institute"
            )
        ) or 0,
        "total_bookings": count(Booking),
        "pending_bookings": db.scalar(
            select(func.count(Booking.id)).where(
                Booking.status == "pending"
            )
        ) or 0,
        "completed_bookings": db.scalar(
            select(func.count(Booking.id)).where(
                Booking.status == "completed"
            )
        ) or 0,
        "total_listings": count(Listing),
        "total_orders": count(Order),
    }


# USERS MANAGEMENT - READ ONLY
@router.get("/users")
def admin_users(
    admin: User = Depends(require_admin),
    db: Session = Depends(get_db),
):
    users = db.scalars(
        select(User).order_by(User.id.desc())
    ).all()

    return [
        {
            "id": user.id,
            "full_name": user.full_name,
            "email": user.email,
            "role": user.role,
            "created_at": user.created_at,
        }
        for user in users
    ]


# BOOKINGS MONITORING
@router.get("/bookings")
def admin_bookings(
    admin: User = Depends(require_admin),
    db: Session = Depends(get_db),
):
    rows = db.execute(
        select(
            Booking,
            User.full_name.label("student_name"),
        )
        .join(User, Booking.student_id == User.id)
        .order_by(Booking.id.desc())
    ).all()

    return [
        {
            "id": booking.id,
            "student_id": booking.student_id,
            "student_name": student_name,
            "teacher_id": booking.teacher_id,
            "scheduled_at": booking.scheduled_at,
            "duration_minutes": booking.duration_minutes,
            "status": booking.status,
        }
        for booking, student_name in rows
    ]


# MARKETPLACE MANAGEMENT - READ ONLY
@router.get("/listings")
def admin_listings(
    admin: User = Depends(require_admin),
    db: Session = Depends(get_db),
):
    listings = db.scalars(
        select(Listing).order_by(Listing.id.desc())
    ).all()

    return [
        {
            "id": item.id,
            "seller_id": item.seller_id,
            "title": item.title,
            "category": item.category,
            "price_pkr": item.price_pkr,
        }
        for item in listings
    ]
