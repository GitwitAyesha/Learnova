# Learnova Backend — FastAPI starter

**Purpose:** Drop-in, independent Python backend for the existing Flutter Learnova app. Does not modify `lib/`, `assets/`, or `pubspec.yaml`.

## What works
- Email/password register and login, password hashing using Python scrypt, JWT Bearer auth, `/me`
- User roles: `Student`, `Teacher`, `Institute`; teacher discovery and profile editing
- Forgot password: 4-digit reset OTP, 10-minute expiry, 5 wrong-attempt limit, 60-second resend cooldown; SMTP email OR local console delivery (development only)
- Bookings: create, list, teacher confirmation/completion, cancellation (starter rules)
- Marketplace: create/list resources, unpaid order creation/list
- AI: authenticated `/api/ai/chat` using optional server-side API key
- OpenAPI interactive docs: `/docs`

## Not implemented / production limitations
- No real payment gateway, file uploads, chat, Google sign-in, push notifications, instructor availability conflict checks, AI matching, admin moderation, password-change token revocation, or comprehensive rate limiting.
- No Alembic migrations; `create_all` is only for a fresh prototype database.
- 4-digit OTP has low entropy and is appropriate **only as a prototype**. Before production use longer codes, distributed rate limits, atomic attempt counters, anti-enumeration controls, and monitoring.
- The `/verify-otp` endpoint confirms the code, but `/reset-password` also requires the same code and rechecks it. This is an MVP flow, not a production password-reset session/token system.
- SQLite is the default local database; PostgreSQL recommended for deployment.
- Never expose `.env`, `JWT_SECRET`, `AI_API_KEY`, SMTP credentials, or developer OTP logs.

## Quickstart (Windows PowerShell, inside `learnova_backend`)
```powershell
py -m venv .venv
.\.venv\Scripts\Activate.ps1
# If PowerShell blocks activation: .\.venv\Scripts\python.exe -m pip install -r requirements.txt
python -m pip install -r requirements.txt
Copy-Item .env.example .env
# Edit .env and replace JWT_SECRET with a random 32+ character secret
python -m uvicorn app.main:app --host 0.0.0.0 --port 8000 --reload
```
For activation policy issues, use `\.venv\Scripts\python.exe` in place of `python` and `\.venv\Scripts\python.exe -m uvicorn ...` instead of activating.

Open http://127.0.0.1:8000/docs or http://127.0.0.1:8000/health.

## Flutter API base URL
- Flutter Web on same PC: `http://localhost:8000`
- Android emulator: `http://10.0.2.2:8000`
- Real Android phone: `http://YOUR_PC_LAN_IP:8000` (same Wi-Fi; firewall may need permission)
- Production: HTTPS domain only.

For local Android HTTP testing, Android debug builds may require `android:usesCleartextTraffic="true"` in `android/app/src/debug/AndroidManifest.xml` under `<application>`. Do not enable cleartext HTTP in release builds.

## API JSON examples
Register `POST /api/auth/register`:
```json
{"full_name":"Test Student","email":"student@example.com","phone":"03001234567","password":"Password123","role":"Student"}
```
Login `POST /api/auth/login`:
```json
{"email":"student@example.com","password":"Password123"}
```
Response includes `access_token` and `user`. Pass token as `Authorization: Bearer <access_token>` to protected endpoints.

Forgot password `POST /api/auth/forgot-password`: `{ "email": "student@example.com" }`.
When `APP_ENV=development` and `DEV_SHOW_RESET_CODE=true`, reset code prints in the backend terminal. It is not emailed unless SMTP is configured.
Verify `POST /api/auth/verify-otp`: `{ "email": "student@example.com", "code": "1234" }`.
Reset `POST /api/auth/reset-password`: `{ "email": "student@example.com", "code": "1234", "new_password": "NewPassword123" }`.

## Run tests
```powershell
python -m pytest -q
```

## Git integration
Copy the `learnova_backend` directory into the **Flutter repository root**, alongside `lib` and `pubspec.yaml`. Do not move it inside `lib`. Git ignores `.env`, `.venv`, and local SQLite files. Commit `.env.example` and Python source, not credentials.
