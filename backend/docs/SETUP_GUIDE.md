# Developer Setup & Deployment Guide

This guide outlines step-by-step instructions to get the Amaal Tracker backend running locally for development and prepare it for production.

---

## 💻 1. Local Environment Setup

### Prerequisites
- **Python 3.11+**
- **PostgreSQL** (local instance or Supabase project)

### Step 1: Clone Repository & Create Virtual Environment
```bash
cd backend
python3 -m venv venv
source venv/bin/activate  # On Windows: venv\Scripts\activate
```

### Step 2: Install Dependencies
```bash
pip install -r requirements.txt
```

---

## ⚙️ 2. Environment Configuration

Copy `.env.example` to `.env`:
```bash
cp .env.example .env
```

### Environment Variables Matrix

| Variable | Type | Default / Description |
|---|---|---|
| `PROJECT_NAME` | `string` | `"Amaal Tracker API"` |
| `API_V1_STR` | `string` | `"/api/v1"` |
| `ENVIRONMENT` | `string` | `"development"` or `"production"` |
| `DATABASE_URL` | `string` | Async PostgreSQL URL (`postgresql+asyncpg://...`) |
| `JWT_SECRET` | `string` | Secret key for signing application access/refresh tokens |
| `JWT_ALGORITHM` | `string` | `"HS256"` |
| `ACCESS_TOKEN_EXPIRE_MINUTES` | `int` | `30` |
| `REFRESH_TOKEN_EXPIRE_DAYS` | `int` | `30` |
| `RESET_TOKEN_EXPIRE_MINUTES` | `int` | `15` |
| `OTP_EXPIRE_MINUTES` | `int` | `10` |
| `OTP_RATE_LIMIT_SECONDS` | `int` | `60` |
| `OTP_MAX_ATTEMPTS` | `int` | `5` |
| `RESEND_API_KEY` | `string` | Resend API key (`re_...`). If empty, logs OTP to stdout |
| `RESEND_FROM_EMAIL` | `string` | Registered sender email (`noreply@amaaltracker.com`) |
| `SUPABASE_URL` | `string` | Supabase project URL (`https://xyz.supabase.co`) |
| `SUPABASE_KEY` | `string` | Supabase anon or service role API key |
| `SUPABASE_JWT_SECRET` | `string` | Supabase JWT Secret (found in Supabase Dashboard -> API -> JWT Settings) |

---

## 📧 3. Resend Email Integration Setup

1. Sign up at [resend.com](https://resend.com) and create an API Key.
2. Verify your domain or use Resend's testing domain.
3. Update `.env`:
   ```env
   RESEND_API_KEY="re_123456789"
   RESEND_FROM_EMAIL="onboarding@resend.dev"  # or your verified domain
   ```
4. **Development Mock Mode**: If `RESEND_API_KEY` is left blank, the application will automatically log OTP codes to stdout/console for testing without hitting Resend APIs.

---

## 🔐 4. Supabase Google OAuth Setup

1. In the Supabase Dashboard, go to **Authentication -> Providers -> Google** and enable Google OAuth.
2. Obtain your **Supabase JWT Secret** from **Project Settings -> API -> JWT Settings**.
3. Update `.env`:
   ```env
   SUPABASE_URL="https://your-project.supabase.co"
   SUPABASE_KEY="your-supabase-anon-key"
   SUPABASE_JWT_SECRET="your-supabase-jwt-secret"
   ```
4. **Flow**:
   - The frontend signs in via Supabase Auth (`supabase.auth.signInWithOAuth({ provider: 'google' })`).
   - The frontend sends the resulting Supabase access token to `POST /api/v1/auth/oauth`.
   - The backend verifies the token server-side, registers/fetches the user, and issues application JWT tokens.

---

## 🏃 5. Running the Backend

Start Uvicorn server:
```bash
uvicorn app.main:app --reload --port 8000
```

### Health Check Verification
```bash
curl http://localhost:8000/
# Expected Output: {"status":"ok","message":"Amaal Tracker API is healthy and running"}
```

---

## 🧪 6. Testing Import Integrity

To verify that all routers, services, repositories, and models compile cleanly without circular dependencies:
```bash
python3 -c "import app.main; print('App successfully imported!'); print(list(app.main.app.openapi()['paths'].keys()))"
```
