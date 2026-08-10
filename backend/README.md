# Amaal Tracker - Backend Service

A feature-first, asynchronous FastAPI backend powering authentication, Supabase Google OAuth verification, user onboarding, and OTP-based email verification & password resets. Built with SQLAlchemy 2.0 (Async), PostgreSQL, Resend for email delivery, and JWT session tokens.

---

## Tech Stack

- **Framework**: [FastAPI](https://fastapi.tiangolo.com/) (Async)
- **Validation**: [Pydantic v2](https://docs.pydantic.dev/latest/) & `pydantic-settings`
- **Database & ORM**: PostgreSQL via [Supabase](https://supabase.com/) & [SQLAlchemy 2.0 (Async)](https://docs.sqlalchemy.org/en/20/) + `asyncpg`
- **Authentication**: JWT (`PyJWT`), `passlib` (Bcrypt password hashing), Supabase Auth Token verification
- **Email Delivery**: [Resend API](https://resend.com/) for OTP delivery
- **Architecture**: Feature-first structure (`router → service → repository → model`)

---

## Project Folder Structure

```
backend/
├── app/
│   ├── common/                  # Cross-cutting utils, validators, email wrappers
│   │   ├── email/
│   │   │   └── resend_client.py # Resend API client wrapper (with dev console fallback)
│   │   ├── dependencies.py      # Shared DB session dependencies
│   │   ├── responses.py         # Standardized API envelope (APIResponse[T])
│   │   ├── utils.py             # UTC timestamp helpers
│   │   └── validators.py        # Reusable email & password strength validators
│   ├── core/                    # App configuration, security, & exception handling
│   │   ├── config.py            # Environment settings management
│   │   ├── constants.py           # Enums (Gender, OTP Purpose, Token Types)
│   │   ├── exceptions.py          # Domain-specific custom exceptions
│   │   ├── middleware.py          # Global exception handlers for API responses
│   │   └── security.py            # Password hashing, JWT creation/decoding, OTP, OAuth
│   ├── database/                # Database connections and session management
│   │   ├── base.py              # DeclarativeBase for SQLAlchemy models
│   │   └── session.py           # AsyncEngine & AsyncSession generator
│   ├── features/                # Feature-first domain modules
│   │   ├── auth/                # Authentication, OTP, OAuth, & Password Reset
│   │   │   ├── dependencies.py  # get_current_user Bearer auth dependency
│   │   │   ├── models.py        # OTPToken model
│   │   │   ├── repository.py    # OTP database CRUD operations
│   │   │   ├── router.py        # /api/v1/auth/* endpoints
│   │   │   ├── schemas.py       # Auth request/response Pydantic models
│   │   │   └── service.py       # Authentication business logic
│   │   └── user/                # User profile management
│   │       ├── models.py        # User model
│   │       ├── repository.py    # User database CRUD operations
│   │       ├── router.py        # /api/v1/user/* endpoints
│   │       ├── schemas.py       # User profile request/response schemas
│   │       └── service.py       # User profile business logic
│   ├── main.py                  # FastAPI application entry point
│   └── routers.py               # Aggregated API router (/api/v1)
├── docs/                        # Complete architecture & API documentation
│   ├── API_DOCUMENTATION.md     # Detailed API contract documentation
│   ├── ARCHITECTURE.md          # Architecture & data flow guide
│   └── SETUP_GUIDE.md           # Local setup and environment configuration
├── .env.example                 # Environment variables configuration template
├── .gitignore                   # Git ignore patterns
└── requirements.txt             # Python project dependencies
```

---

## Quick Start

### 1. Prerequisites
- Python 3.11+ installed
- PostgreSQL database or Supabase instance

### 2. Environment Configuration
Copy `.env.example` to `.env`:
```bash
cp .env.example .env
```
Update `.env` with your database credentials, JWT secrets, and API keys.

### 3. Install Dependencies
Create and activate a virtual environment, then install dependencies:
```bash
python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt
```

### 4. Run Development Server
Start the Uvicorn dev server (bound to `0.0.0.0` so mobile devices/emulators on your network can connect via IP):
```bash
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
# OR simply run:
python -m app.main
```
Access interactive API documentation at:
- **Swagger UI**: [http://localhost:8000/api/v1/docs](http://localhost:8000/api/v1/docs)
- **ReDoc**: [http://localhost:8000/api/v1/redoc](http://localhost:8000/api/v1/redoc)

---

## 📑 API Endpoints Summary

### Authentication (`/api/v1/auth`)
| Method | Endpoint | Description | Auth Required |
|---|---|---|---|
| `POST` | `/api/v1/auth/register` | Register new user & dispatch verification OTP | No |
| `POST` | `/api/v1/auth/login` | Login with email & password | No |
| `POST` | `/api/v1/auth/oauth` | Login/Register using Supabase Google OAuth token | No |
| `POST` | `/api/v1/auth/send-otp` | Request OTP for email verification or password reset | No |
| `POST` | `/api/v1/auth/verify-otp` | Verify OTP code & obtain reset token or verify email | No |
| `POST` | `/api/v1/auth/forgot-password` | Request password reset OTP | No |
| `POST` | `/api/v1/auth/reset-password` | Reset password using verified reset token | No |

### User Profile (`/api/v1/user`)
| Method | Endpoint | Description | Auth Required |
|---|---|---|---|
| `GET` | `/api/v1/user/profile` | Get profile details for authenticated user | Yes (Bearer) |
| `PATCH` | `/api/v1/user/profile` | Update profile preferences (gender, etc.) | Yes (Bearer) |

---

## 📚 Detailed Documentation

For full architectural blueprints, API request/response payloads, and developer setup guides, refer to the [`docs/`](file:///home/ariont/Code/Freelance/Amaal-Tracker/backend/docs) directory:

- [📄 Architecture Guide](file:///home/ariont/Code/Freelance/Amaal-Tracker/backend/docs/ARCHITECTURE.md): Strict layer rules (`router → service → repository → model`), exception management, and token security flows.
- [📄 API Documentation](file:///home/ariont/Code/Freelance/Amaal-Tracker/backend/docs/API_DOCUMENTATION.md): Detailed request and response payloads for all endpoints.
- [📄 Setup Guide](file:///home/ariont/Code/Freelance/Amaal-Tracker/backend/docs/SETUP_GUIDE.md): Developer onboarding, Supabase OAuth setup, and Resend transactional email setup.
- [📮 Postman Collection](file:///home/ariont/Code/Freelance/Amaal-Tracker/backend/docs/amaal_tracker_postman_collection.json): Ready-to-import Postman collection with test scripts and auto-captured access tokens.

