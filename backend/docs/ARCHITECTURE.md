# Architectural Blueprint

## Overview

The Amaal Tracker backend adheres to a **Feature-First, Layered Architecture**. Each feature domain (e.g., `auth`, `user`) is isolated within its own folder under `app/features/`, containing all components necessary for that domain.

---

## 🏛 Layering Rules

All code components strictly adhere to the following unidirectional data flow:

```
 HTTP Request
      │
      ▼
   [ Router ]       <-- Input validation (Pydantic), endpoint docstrings, response wrapping
      │
      ▼
   [ Service ]      <-- Pure business logic, token generation, email dispatch (NO raw DB queries)
      │
      ▼
 [ Repository ]     <-- Database access layer, SQLAlchemy ORM queries (NO business logic)
      │
      ▼
    [ Model ]       <-- Database tables & schemas (SQLAlchemy DeclarativeBase)
```

### Layer Responsibilities

1. **Routers (`router.py`)**:
   - Receive HTTP requests and validate schemas.
   - Inject dependencies (`get_db`, `get_current_user`).
   - Call service methods.
   - Wrap output in standard HTTP envelope responses (`success_response`).
   - **Rule**: Routers MUST NOT contain business logic or raw database operations.

2. **Services (`service.py`)**:
   - Execute domain logic, orchestrate workflows (e.g., check rate limits, hash passwords, verify tokens, send emails via Resend).
   - Return Pydantic response models or primitives.
   - **Rule**: Services MUST NOT write direct SQL or SQLAlchemy `select()` / `update()` queries. All persistence must go through Repositories.

3. **Repositories (`repository.py`)**:
   - Perform database queries using SQLAlchemy `AsyncSession`.
   - Manage model instantiation, flushing, refreshing, and query execution.
   - **Rule**: Repositories MUST ONLY handle database access.

4. **Models (`models.py`)**:
   - Define database tables using SQLAlchemy 2.0 `DeclarativeBase` and `mapped_column`.

5. **Schemas (`schemas.py`)**:
   - Pydantic v2 schemas used for validating HTTP request payloads and formatting API response data. Include `# TODO(yusu): confirm field` comments for easy field revisions.

---

## 🔒 Security & Token Architecture

```
                       ┌─────────────────────────┐
                       │   Supabase Google OAuth │
                       └────────────┬────────────┘
                                    │ (Frontend submits Supabase Access Token)
                                    ▼
┌──────────────────┐   ┌─────────────────────────┐   ┌──────────────────────────┐
│ Password Register├──►│ Server-Side Token Check ├──►│ Issue App Access Token   │
└──────────────────┘   └─────────────────────────┘   │ & Refresh Token (JWT)    │
                                                     └────────────┬─────────────┘
                                                                  │
                                                                  ▼
                                                     ┌──────────────────────────┐
                                                     │ Bearer Auth Header       │
                                                     │ (get_current_user)       │
                                                     └──────────────────────────┘
```

1. **Password Hashing**: Passlib with Bcrypt algorithm (`core/security.py`).
2. **Session JWTs**: Short-lived Access Tokens (30 minutes) and long-lived Refresh Tokens (30 days) signed by our application secret key.
3. **Supabase Google OAuth**: The backend receives the Supabase-issued token, verifies it server-side (`verify_supabase_token`), extracts user claims, registers/retrieves the user, and issues application JWTs.
4. **OTP Security**: OTP codes are 6-digit numeric strings hashed using Bcrypt before database storage. Constant-time compare is enforced on verification. Rate limiting restricts generation to 1 OTP per 60s per email+purpose.

---

## 📦 Error Envelope & Exception Handling

All exceptions (both custom domain exceptions and FastAPI HTTP exceptions) are intercepted by custom exception handlers in [`app/core/middleware.py`](file:///home/ariont/Code/Freelance/Amaal-Tracker/backend/app/core/middleware.py) and formatted into a uniform API response envelope:

### Success Envelope
```json
{
  "success": true,
  "message": "Operation completed successfully",
  "data": { ... },
  "error": null
}
```

### Error Envelope
```json
{
  "success": false,
  "message": "Invalid email or password",
  "data": null,
  "error": null
}
```
