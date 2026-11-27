from datetime import datetime
from typing import Literal
from pydantic import BaseModel, ConfigDict, EmailStr, Field, field_validator

Role = Literal["Student", "Teacher", "Institute"]


class RegisterIn(BaseModel):
    full_name: str = Field(min_length=2, max_length=120)
    email: EmailStr
    phone: str | None = Field(default=None, max_length=24)
    password: str = Field(min_length=8, max_length=128)
    role: Role

    @field_validator("password")
    @classmethod
    def password_rule(cls, value: str):
        if not any(c.isdigit() for c in value):
            raise ValueError("Password must contain at least one number")
        return value


class LoginIn(BaseModel):
    email: EmailStr
    password: str


class UserOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)
    id: int
    full_name: str
    email: EmailStr
    phone: str | None
    role: Role
    bio: str | None
    expertise: str | None
    hourly_rate: int | None
    created_at: datetime


class TokenOut(BaseModel):
    access_token: str
    token_type: str = "bearer"
    user: UserOut


class ProfileUpdate(BaseModel):
    full_name: str | None = Field(default=None, min_length=2, max_length=120)
    phone: str | None = Field(default=None, max_length=24)
    bio: str | None = Field(default=None, max_length=3000)
    expertise: str | None = Field(default=None, max_length=255)
    hourly_rate: int | None = Field(default=None, ge=0, le=1000000)


class EmailIn(BaseModel):
    email: EmailStr


class VerifyOtpIn(EmailIn):
    code: str = Field(pattern=r"^\d{4}$")


class ResetPasswordIn(VerifyOtpIn):
    new_password: str = Field(min_length=8, max_length=128)

    @field_validator("new_password")
    @classmethod
    def password_rule(cls, value: str):
        if not any(c.isdigit() for c in value):
            raise ValueError("Password must contain at least one number")
        return value


class BookingIn(BaseModel):
    teacher_id: int
    scheduled_at: datetime
    duration_minutes: int = Field(ge=15, le=240)
    note: str | None = Field(default=None, max_length=1000)


class BookingOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)
    id: int
    student_id: int
    teacher_id: int
    scheduled_at: datetime
    duration_minutes: int
    status: str
    note: str | None
    created_at: datetime


class ListingIn(BaseModel):
    title: str = Field(min_length=3, max_length=150)
    description: str = Field(min_length=10, max_length=5000)
    category: str = Field(min_length=2, max_length=50)
    price_pkr: int = Field(ge=0, le=10000000)


class ListingOut(ListingIn):
    model_config = ConfigDict(from_attributes=True)
    id: int
    seller_id: int
    created_at: datetime


class OrderOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)
    id: int
    buyer_id: int
    listing_id: int
    status: str
    created_at: datetime


class AIChatIn(BaseModel):
    message: str = Field(min_length=1, max_length=2000)


class AIChatOut(BaseModel):
    reply: str
