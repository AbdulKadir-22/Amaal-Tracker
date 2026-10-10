# Amaal Tracker

An offline-first Islamic worship companion for tracking daily ibadah — prayers, duas, Qibla and
daily progress — across a Flutter app, a FastAPI backend and a React admin dashboard.

> **Contributors: read [`rules.md`](rules.md) first.** It defines the folder structure, the
> no-hardcoding / maximum-reuse rules, and the full inventory of what is already built.

---

## What It Does

Amaal Tracker guides a Muslim through the five daily prayers with per-prayer status logging,
components (fard, sunnah, qadha), streaks and monthly calendars. It ships a dua library with
categories, search, bookmarks, favourites, recitation counts and user-created duas, a live Qibla
compass, and a home dashboard showing the Hijri date, prayer progress and daily ibadah tiles.
Ramadan and menstrual-cycle modes re-theme and adapt the experience. Authentication covers
email/password, Google OAuth, OTP verification and password reset. Everything is stored locally
first (Hive / SQLite) and synced to the backend when online.

**Languages:** English · العربية · اردو · हिंदी (Arabic and Urdu render right-to-left).

---

## Repository Layout

```
Amaal-Tracker/
├── frontend/     Flutter app — Android, iOS, Web, Windows, macOS, Linux
├── backend/      FastAPI service — auth, user profile, OTP email delivery
├── admin/        React + Vite admin dashboard (scaffold)
├── docs/         PRD and design references (docs/Designs/*.pdf)
├── .github/      CI workflows — one per workspace, triggered by path filters
├── rules.md      Project rules — structure, reuse policy, completed-work inventory
└── README.md
```

---

## Tech Stack

| Workspace | Stack |
| --- | --- |
| **frontend** | Flutter · Dart SDK ^3.11 · Riverpod · GoRouter · Hive · sqflite · SharedPreferences · flutter_secure_storage · Supabase Auth · geolocator · flutter_compass · adhan · hijri |
| **backend** | Python 3.11+ · FastAPI (async) · Pydantic v2 · SQLAlchemy 2.0 async · PostgreSQL (Supabase) · Alembic · PyJWT · passlib/bcrypt · Resend · Docker / Wrangler worker |
| **admin** | React 19 · Vite · ESLint |

---

## Architecture at a Glance

**Frontend — feature-first Clean Architecture, offline-first.**

```
lib/
├── app/         App shell: router, theme, DI, localization
├── core/        Feature-agnostic infrastructure (network, storage, sync, widgets)
├── constants/   Every static value — colours, strings, assets, keys, enums
└── features/    One self-contained module per feature
    └── <feature>/{data, domain, presentation}
```

Data flows **screen → provider → use case → repository → datasource**, with local storage written
first and `SyncService` flushing queued changes when connectivity returns.

**Backend — strict `router → service → repository → model` layering.** Every response uses the
envelope `{ success, message, data, error }`.

---

## Current Status

| Area | Status |
| --- | --- |
| Feature modules | **10** — 5 implemented, 5 stubbed |
| Screens | **30** files — 21 implemented, 8 placeholders, 1 unreferenced |
| Routes | 32 `GoRoute` entries across 5 bottom-nav tab branches |
| Widgets / Models / Use cases | 69 / 11 / 9 |
| Frontend tests | 9 test files |
| Backend endpoints | 9 across 2 features (`auth`, `user`) |

**Complete:** authentication (email + Google OAuth + OTP), home dashboard with Ramadan and menstrual
modes, salah tracking with calendar/history/streaks, dua library with bookmarks, favourites,
recitation counts and custom duas, Qibla compass.

**Not built yet:** profile & settings content, notifications, fasting, Quran, Nawafil, Zikr,
self-reflection, salah insights & sharing, scheduled dua reminders, admin features, remote sync for
the local-only features, and push notifications. Home's prayer times and ibadah progress still come
from temporary mocks.

A detailed feature-by-feature breakdown lives in [`rules.md`](rules.md#6-what-is-completed).

---

## Getting Started

Each workspace is self-contained — install and run from inside its folder.

### Frontend (Flutter)

```bash
cd frontend
flutter pub get

# .env is bundled as an asset, so it must exist before running
cat > .env <<'EOF'
API_BASE_URL=http://localhost:8000/api/v1
SUPABASE_URL=https://<project>.supabase.co
SUPABASE_ANON_KEY=<anon-key>
SUPABASE_REDIRECT_URL=amaaltracker://login-callback
EOF

flutter run                 # add -d <device> to pick a target
flutter analyze && flutter test
```

### Backend (FastAPI)

```bash
cd backend
python3 -m venv venv && source venv/bin/activate
pip install -r requirements.txt
cp .env.example .env        # fill in DB URL, JWT secret, Resend + Supabase keys
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

- Swagger UI — <http://localhost:8000/api/v1/docs>
- ReDoc — <http://localhost:8000/api/v1/redoc>
- Deeper guides: [`backend/docs/ARCHITECTURE.md`](backend/docs/ARCHITECTURE.md),
  [`API_DOCUMENTATION.md`](backend/docs/API_DOCUMENTATION.md),
  [`SETUP_GUIDE.md`](backend/docs/SETUP_GUIDE.md)

### Admin (React + Vite)

```bash
cd admin
npm install
npm run dev                 # lint: npm run lint · build: npm run build
```

---

## API Summary

| Method | Endpoint | Description | Auth |
| --- | --- | --- | --- |
| `POST` | `/api/v1/auth/register` | Register and dispatch a verification OTP | — |
| `POST` | `/api/v1/auth/login` | Email + password login | — |
| `POST` | `/api/v1/auth/oauth` | Google OAuth via Supabase access token | — |
| `POST` | `/api/v1/auth/send-otp` | Request an OTP (verify email / reset password) | — |
| `POST` | `/api/v1/auth/verify-otp` | Verify OTP — returns tokens or a reset token | — |
| `POST` | `/api/v1/auth/forgot-password` | Request a password-reset OTP | — |
| `POST` | `/api/v1/auth/reset-password` | Set a new password with the reset token | — |
| `GET` | `/api/v1/user/profile` | Fetch the authenticated user's profile | Bearer |
| `PATCH` | `/api/v1/user/profile` | Update profile attributes (e.g. gender) | Bearer |

Security: bcrypt password hashing · 30-minute access JWTs + 30-day refresh JWTs · bcrypt-hashed
6-digit OTPs with constant-time comparison and 60-second rate limiting · server-side Supabase token
verification.

---

## Continuous Integration

Three path-scoped GitHub Actions workflows run on pushes and PRs to `main` / `dev`:

| Workflow | Runs |
| --- | --- |
| `frontend-ci.yml` | `flutter analyze` · `flutter test` · `flutter build apk --debug` |
| `backend-ci.yml` | `flake8` · `pytest` |
| `admin-ci.yml` | `npm run lint` · `npm run build` |

---

## Documentation

| Document | Covers |
| --- | --- |
| [`rules.md`](rules.md) | Folder structure, reuse & no-hardcoding rules, completed-work inventory, Definition of Done |
| [`frontend/docs/folder_structure.md`](frontend/docs/folder_structure.md) | Frontend layering, offline-first strategy, adding a new feature step by step |
| [`frontend/docs/coding_practices.md`](frontend/docs/coding_practices.md) | Asset constants, import style, widget reuse protocol, error handling |
| [`backend/docs/`](backend/docs) | Backend architecture, API contract, setup guide, Postman collection |
| [`docs/Designs/`](docs/Designs) | UI design references (Authentication, Home, Salah, Dua) |

---

*Last updated: 2026-10-02 · Branch: `dua`*
