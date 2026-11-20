from fastapi import APIRouter, Depends, HTTPException, Query
from sqlalchemy import select
from sqlalchemy.orm import Session
from app.core.database import get_db
from app.core.security import current_user
from app.models import User
from app.schemas import ProfileUpdate, UserOut

router = APIRouter(prefix="/api/users", tags=["Users and instructors"])


@router.patch("/me", response_model=UserOut)
def update_profile(body: ProfileUpdate, user: User = Depends(current_user), db: Session = Depends(get_db)):
    updates = body.model_dump(exclude_unset=True)
    if user.role != "Teacher" and any(k in updates for k in ("expertise", "hourly_rate")):
        raise HTTPException(status_code=403, detail="Only teachers can set expertise and hourly rate")
    for field, value in updates.items():
        setattr(user, field, value)
    db.commit()
    db.refresh(user)
    return user


@router.get("/instructors", response_model=list[UserOut])
def instructors(q: str | None = None, limit: int = Query(20, ge=1, le=100), offset: int = Query(0, ge=0), db: Session = Depends(get_db)):
    stmt = select(User).where(User.role == "Teacher")
    if q:
        stmt = stmt.where((User.full_name.ilike(f"%{q}%")) | (User.expertise.ilike(f"%{q}%")))
    return db.scalars(stmt.order_by(User.id.desc()).offset(offset).limit(limit)).all()


@router.get("/instructors/{teacher_id}", response_model=UserOut)
def instructor_detail(teacher_id: int, db: Session = Depends(get_db)):
    teacher = db.get(User, teacher_id)
    if teacher is None or teacher.role != "Teacher":
        raise HTTPException(status_code=404, detail="Instructor not found")
    return teacher
