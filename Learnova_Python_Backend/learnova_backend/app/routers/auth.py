import hashlib
import hmac
import secrets
import smtplib
from datetime import datetime, timedelta, timezone
from email.message import EmailMessage
from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy import select
from sqlalchemy.orm import Session
from app.core.config import get_settings
from app.core.database import get_db
from app.core.security import create_token, current_user, hash_password, verify_password
from app.models import ResetCode, User
from app.schemas import EmailIn, LoginIn, RegisterIn, ResetPasswordIn, TokenOut, UserOut, VerifyOtpIn

router = APIRouter(prefix="/api/auth", tags=["Authentication"])


def norm_email(email: str) -> str:
    return email.strip().lower()


def otp_hash(code: str) -> str:
    return hmac.new(get_settings().jwt_secret.encode(), code.encode(), hashlib.sha256).hexdigest()


def latest_code(db: Session, user_id: int) -> ResetCode | None:
    return db.scalar(select(ResetCode).where(ResetCode.user_id == user_id, ResetCode.used.is_(False)).order_by(ResetCode.id.desc()))


def send_reset_email(to: str, code: str) -> None:
    s = get_settings()
    if not (s.smtp_host and s.smtp_from):
        if s.app_env == "development" and s.dev_show_reset_code:
            print(f"[LOCAL DEVELOPMENT ONLY] Reset OTP for {to}: {code}")
            return
        raise HTTPException(status_code=503, detail="Email delivery not configured")
    msg = EmailMessage()
    msg["Subject"] = "Learnova password reset code"
    msg["From"] = s.smtp_from
    msg["To"] = to
    msg.set_content(f"Your Learnova reset code is {code}. It expires in 10 minutes. If you did not request it, ignore this email.")
    try:
        with smtplib.SMTP(s.smtp_host, s.smtp_port, timeout=10) as server:
            if s.smtp_use_tls:
                server.starttls()
            if s.smtp_username:
                server.login(s.smtp_username, s.smtp_password)
            server.send_message(msg)
    except (OSError, smtplib.SMTPException) as exc:
        raise HTTPException(status_code=503, detail="Email delivery failed") from exc


@router.post("/register", response_model=TokenOut, status_code=201)
def register(body: RegisterIn, db: Session = Depends(get_db)):
    email = norm_email(str(body.email))
    if db.scalar(select(User).where(User.email == email)):
        raise HTTPException(status_code=409, detail="Email already registered")
    user = User(full_name=body.full_name.strip(), email=email, phone=body.phone, role=body.role, password_hash=hash_password(body.password))
    db.add(user)
    db.commit()
    db.refresh(user)
    return TokenOut(access_token=create_token(user.id), user=UserOut.model_validate(user))


@router.post("/login", response_model=TokenOut)
def login(body: LoginIn, db: Session = Depends(get_db)):
    user = db.scalar(select(User).where(User.email == norm_email(str(body.email))))
    if user is None or not verify_password(body.password, user.password_hash):
        raise HTTPException(status_code=401, detail="Invalid email or password")
    return TokenOut(access_token=create_token(user.id), user=UserOut.model_validate(user))


@router.get("/me", response_model=UserOut)
def me(user: User = Depends(current_user)):
    return user


@router.post("/forgot-password")
def forgot_password(body: EmailIn, db: Session = Depends(get_db)):
    user = db.scalar(select(User).where(User.email == norm_email(str(body.email))))
    message = {"message": "If the email exists, a reset code has been requested"}
    if user is None:
        return message
    now = datetime.now(timezone.utc)
    previous = latest_code(db, user.id)
    if previous is not None:
        created = previous.created_at.replace(tzinfo=timezone.utc) if previous.created_at.tzinfo is None else previous.created_at
        if (now - created).total_seconds() < 60:
            return message
    code = f"{secrets.randbelow(10000):04d}"
    send_reset_email(user.email, code)
    if previous is not None:
        previous.used = True
    db.add(ResetCode(user_id=user.id, code_hash=otp_hash(code), expires_at=now + timedelta(minutes=10)))
    db.commit()
    return message


def check_code(db: Session, email: str, code: str, increment: bool = True) -> ResetCode:
    user = db.scalar(select(User).where(User.email == norm_email(email)))
    record = latest_code(db, user.id) if user else None
    if record is None:
        raise HTTPException(status_code=400, detail="Invalid or expired code")
    expires = record.expires_at.replace(tzinfo=timezone.utc) if record.expires_at.tzinfo is None else record.expires_at
    if expires <= datetime.now(timezone.utc) or record.attempts >= 5:
        raise HTTPException(status_code=400, detail="Invalid or expired code")
    if increment:
        record.attempts += 1
        db.commit()
    if not hmac.compare_digest(record.code_hash, otp_hash(code)):
        raise HTTPException(status_code=400, detail="Invalid or expired code")
    return record


@router.post("/verify-otp")
def verify_otp(body: VerifyOtpIn, db: Session = Depends(get_db)):
    record = check_code(db, str(body.email), body.code)
    record.verified = True
    db.commit()
    return {"message": "Code verified"}


@router.post("/reset-password")
def reset_password(body: ResetPasswordIn, db: Session = Depends(get_db)):
    record = check_code(db, str(body.email), body.code)
    if not record.verified:
        raise HTTPException(status_code=400, detail="Verify code before resetting password")
    user = db.get(User, record.user_id)
    user.password_hash = hash_password(body.new_password)
    record.used = True
    db.commit()
    return {"message": "Password updated. Please log in again."}
