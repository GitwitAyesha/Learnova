import os
import tempfile
from pathlib import Path

# Set environment before importing application modules
TEST_DB = Path(tempfile.gettempdir()) / f"learnova_test_{os.getpid()}.db"
os.environ["DATABASE_URL"] = f"sqlite:///{TEST_DB.as_posix()}"
os.environ["JWT_SECRET"] = "unit-test-only-long-secret-do-not-use-in-real-app"
os.environ["APP_ENV"] = "development"
os.environ["DEV_SHOW_RESET_CODE"] = "true"

from fastapi.testclient import TestClient
from app.main import app


def test_auth_and_booking_flow():
    with TestClient(app) as client:
        assert client.get("/health").json()["status"] == "ok"
        student = client.post("/api/auth/register", json={"full_name": "Demo Student", "email": "student@example.com", "phone": "03001234567", "password": "Pass12345", "role": "Student"})
        assert student.status_code == 201, student.text
        token = student.json()["access_token"]
        assert client.get("/api/auth/me", headers={"Authorization": f"Bearer {token}"}).json()["role"] == "Student"
        assert client.post("/api/auth/login", json={"email": "student@example.com", "password": "wrong"}).status_code == 401
        teacher = client.post("/api/auth/register", json={"full_name": "Demo Teacher", "email": "teacher@example.com", "password": "Pass12345", "role": "Teacher"})
        assert teacher.status_code == 201
        teacher_id = teacher.json()["user"]["id"]
        assert client.get("/api/users/instructors").json()[0]["id"] == teacher_id
        import datetime
        dt = (datetime.datetime.now(datetime.timezone.utc) + datetime.timedelta(days=2)).isoformat()
        booking = client.post("/api/bookings", json={"teacher_id": teacher_id, "scheduled_at": dt, "duration_minutes": 60}, headers={"Authorization": f"Bearer {token}"})
        assert booking.status_code == 201, booking.text
        assert booking.json()["status"] == "pending"
        assert client.get("/api/bookings", headers={"Authorization": f"Bearer {token}"}).status_code == 200
        listing = client.post("/api/marketplace/listings", json={"title": "Dart study notes", "description": "Introductory study notes for Dart programming", "category": "Notes", "price_pkr": 500}, headers={"Authorization": f"Bearer {token}"})
        assert listing.status_code == 201, listing.text
        assert client.get("/api/marketplace/listings").status_code == 200
        assert client.post("/api/ai/chat", json={"message": "Hello"}, headers={"Authorization": f"Bearer {token}"}).status_code == 503
