
from fastapi import APIRouter, Depends, HTTPException
from pydantic import BaseModel
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.core.security import current_user
from app.models import User

router = APIRouter(
    prefix="/api/teacher/availability",
    tags=["Teacher Availability"]
)

class AvailabilityUpdate(BaseModel):
    is_available: bool

# Temporary in-memory status is NOT used.
# Availability will be stored in PostgreSQL.
from sqlalchemy import Column, Integer, Boolean, ForeignKey
from app.core.database import Base

class TeacherAvailability(Base):
    __tablename__ = "teacher_availability"

    id = Column(Integer, primary_key=True)
    teacher_id = Column(
        Integer,
        ForeignKey("users.id"),
        unique=True,
        nullable=False
    )
    is_available = Column(Boolean, default=False)

@router.get("")
def get_availability(
    db: Session = Depends(get_db),
    user: User = Depends(current_user)
):
    if str(user.role).lower() != "teacher":
        raise HTTPException(403, "Teachers only")

    record = db.query(TeacherAvailability).filter(
        TeacherAvailability.teacher_id == user.id
    ).first()

    return {
        "is_available": record.is_available if record else False
    }

@router.patch("")
def update_availability(
    data: AvailabilityUpdate,
    db: Session = Depends(get_db),
    user: User = Depends(current_user)
):
    if str(user.role).lower() != "teacher":
        raise HTTPException(403, "Teachers only")

    record = db.query(TeacherAvailability).filter(
        TeacherAvailability.teacher_id == user.id
    ).first()

    if record is None:
        record = TeacherAvailability(
            teacher_id=user.id,
            is_available=data.is_available
        )
        db.add(record)
    else:
        record.is_available = data.is_available

    db.commit()

    return {"is_available": record.is_available}
