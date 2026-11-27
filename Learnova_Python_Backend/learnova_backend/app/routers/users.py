
from fastapi import APIRouter, Depends, HTTPException, Query
from sqlalchemy import select
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.core.security import current_user
from app.models import Booking, User
from app.schemas import ProfileUpdate, UserOut


router = APIRouter(
    prefix="/api/users",
    tags=["Users and instructors"],
)


# UPDATE LOGGED-IN USER PROFILE
@router.patch("/me", response_model=UserOut)
def update_profile(
    body: ProfileUpdate,
    user: User = Depends(current_user),
    db: Session = Depends(get_db),
):
    updates = body.model_dump(exclude_unset=True)

    if user.role != "Teacher" and any(
        key in updates
        for key in ("expertise", "hourly_rate")
    ):
        raise HTTPException(
            status_code=403,
            detail=(
                "Only teachers can set expertise "
                "and hourly rate"
            ),
        )

    for field, value in updates.items():
        setattr(user, field, value)

    db.commit()
    db.refresh(user)

    return user


# GET ALL INSTRUCTORS
@router.get(
    "/instructors",
    response_model=list[UserOut],
)
def instructors(
    q: str | None = None,
    limit: int = Query(20, ge=1, le=100),
    offset: int = Query(0, ge=0),
    db: Session = Depends(get_db),
):
    stmt = select(User).where(
        User.role == "Teacher"
    )

    if q:
        stmt = stmt.where(
            (User.full_name.ilike(f"%{q}%"))
            | (User.expertise.ilike(f"%{q}%"))
        )

    return db.scalars(
        stmt.order_by(User.id.desc())
        .offset(offset)
        .limit(limit)
    ).all()


# GET INSTRUCTOR DETAILS
@router.get(
    "/instructors/{teacher_id}",
    response_model=UserOut,
)
def instructor_detail(
    teacher_id: int,
    db: Session = Depends(get_db),
):
    teacher = db.get(User, teacher_id)

    if teacher is None or teacher.role != "Teacher":
        raise HTTPException(
            status_code=404,
            detail="Instructor not found",
        )

    return teacher


# GET REAL STUDENTS OF LOGGED-IN TEACHER
@router.get("/teacher/students")
def get_teacher_students(
    user: User = Depends(current_user),
    db: Session = Depends(get_db),
):
    # Only teacher accounts can access this endpoint.
    if user.role != "Teacher":
        raise HTTPException(
            status_code=403,
            detail="Only teachers can access students",
        )

    # Join bookings with real student accounts.
    # Only bookings belonging to this teacher.
    rows = db.execute(
        select(Booking, User)
        .join(
            User,
            Booking.student_id == User.id,
        )
        .where(
            Booking.teacher_id == user.id,
        )
        .order_by(
            Booking.scheduled_at.desc(),
        )
    ).all()

    students = {}

    for booking, student in rows:
        student_id = student.id

        if student_id not in students:
            students[student_id] = {
                "student_id": student_id,
                "full_name": student.full_name,
                "total_bookings": 0,
                "pending_bookings": 0,
                "confirmed_bookings": 0,
                "completed_bookings": 0,
                "cancelled_bookings": 0,
                "latest_session": None,
            }

        record = students[student_id]

        # Total real bookings
        record["total_bookings"] += 1

        # Count actual booking statuses.
        status = (booking.status or "").lower()

        status_key = f"{status}_bookings"

        if status_key in record:
            record[status_key] += 1

        # First row is the latest booking,
        # because query is sorted descending.
        if record["latest_session"] is None:
            if booking.scheduled_at is not None:
                record["latest_session"] = (
                    booking.scheduled_at.isoformat()
                )

    result = list(students.values())

    # Determine active student status.
    for student in result:
        student["is_active"] = (
            student["pending_bookings"] > 0
            or student["confirmed_bookings"] > 0
        )

    return result
