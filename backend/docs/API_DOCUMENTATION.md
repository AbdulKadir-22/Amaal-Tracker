# API Endpoint Specification

All responses are wrapped in a standard JSON response envelope:
```json
{
  "success": boolean,
  "message": "string",
  "data": object | array | null,
  "error": object | null
}
```

---

## 🔑 Authentication Endpoints (`/api/v1/auth`)

### 1. Register User
- **Endpoint**: `POST /api/v1/auth/register`
- **Auth Required**: No
- **Description**: Registers a new user account in an unverified state (`is_verified = False`) and sends an email verification OTP via Resend.

#### Request Body
```json
{
  "name": "Jane Doe",
  "email": "jane@example.com",
  "password": "Password123!"
}
```

#### Success Response (`201 Created`)
```json
{
  "success": true,
  "message": "Registration successful. Please verify your email using the OTP sent to your email address.",
  "data": {
    "user": {
      "id": "9b1deb4d-3b7d-4bad-9bdd-2b0d7b3dcb6d",
      "name": "Jane Doe",
      "email": "jane@example.com",
      "gender": "male",
      "is_verified": false,
      "created_at": "2026-08-10T11:00:00Z"
    },
    "message": "Registration successful. Please verify your email using the OTP sent to your email address."
  },
  "error": null
}
```

---

### 2. Login User
- **Endpoint**: `POST /api/v1/auth/login`
- **Auth Required**: No
- **Description**: Authenticates user using email and password. Requires `is_verified == True`.

#### Request Body
```json
{
  "email": "jane@example.com",
  "password": "Password123!"
}
```

#### Success Response (`200 OK`)
```json
{
  "success": true,
  "message": "Login successful",
  "data": {
    "access_token": "eyJhbGciOiJIUzI1Ni...",
    "refresh_token": "eyJhbGciOiJIUzI1Ni...",
    "token_type": "bearer",
    "expires_in": 1800
  },
  "error": null
}
```

---

### 3. Supabase OAuth Login (Google Sign-In)
- **Endpoint**: `POST /api/v1/auth/oauth`
- **Auth Required**: No
- **Description**: Verifies Supabase access token issued after Google OAuth sign-in on the frontend. Automatically registers missing users and marks them as verified.

#### Request Body
```json
{
  "provider": "google",
  "supabase_access_token": "supabase_access_token_string_here"
}
```

#### Success Response (`200 OK`)
```json
{
  "success": true,
  "message": "OAuth authentication successful",
  "data": {
    "access_token": "eyJhbGciOiJIUzI1Ni...",
    "refresh_token": "eyJhbGciOiJIUzI1Ni...",
    "token_type": "bearer",
    "expires_in": 1800
  },
  "error": null
}
```

---

### 4. Send OTP Code
- **Endpoint**: `POST /api/v1/auth/send-otp`
- **Auth Required**: No
- **Description**: Dispatches a 6-digit OTP code to the requested email for `verify_email` or `password_reset`. Rate limited to 1 request per 60 seconds per email+purpose.

#### Request Body
```json
{
  "email": "jane@example.com",
  "purpose": "verify_email"
}
```

#### Success Response (`200 OK`)
```json
{
  "success": true,
  "message": "Verification OTP has been sent to your email address.",
  "data": null,
  "error": null
}
```

---

### 5. Verify OTP Code
- **Endpoint**: `POST /api/v1/auth/verify-otp`
- **Auth Required**: No
- **Description**: Validates submitted OTP. Returns auto-login tokens if `purpose == "verify_email"`, or a short-lived `reset_token` if `purpose == "password_reset"`.

#### Request Body
```json
{
  "email": "jane@example.com",
  "otp": "123456",
  "purpose": "verify_email"
}
```

#### Success Response (`200 OK`)
```json
{
  "success": true,
  "message": "Email address verified successfully.",
  "data": {
    "message": "Email address verified successfully.",
    "reset_token": null,
    "tokens": {
      "access_token": "eyJhbGciOiJIUzI1Ni...",
      "refresh_token": "eyJhbGciOiJIUzI1Ni...",
      "token_type": "bearer",
      "expires_in": 1800
    }
  },
  "error": null
}
```

---

### 6. Forgot Password
- **Endpoint**: `POST /api/v1/auth/forgot-password`
- **Auth Required**: No
- **Description**: Sends a password reset OTP if the account exists. Always returns a generic success message to prevent user enumeration.

#### Request Body
```json
{
  "email": "jane@example.com"
}
```

#### Success Response (`200 OK`)
```json
{
  "success": true,
  "message": "If an account exists with this email, a password reset code has been sent.",
  "data": null,
  "error": null
}
```

---

### 7. Reset Password
- **Endpoint**: `POST /api/v1/auth/reset-password`
- **Auth Required**: No (Requires `reset_token` from `verify-otp`)
- **Description**: Updates user password using a verified reset token.

#### Request Body
```json
{
  "email": "jane@example.com",
  "reset_token": "eyJhbGciOiJIUzI1Ni...",
  "new_password": "NewSecurePassword123!"
}
```

#### Success Response (`200 OK`)
```json
{
  "success": true,
  "message": "Password reset successfully. You can now log in with your new password.",
  "data": null,
  "error": null
}
```

---

## 👤 User Profile Endpoints (`/api/v1/user`)

### 8. Get User Profile
- **Endpoint**: `GET /api/v1/user/profile`
- **Auth Required**: Yes (`Authorization: Bearer <access_token>`)
- **Description**: Fetches current profile details.

#### Headers
```http
Authorization: Bearer eyJhbGciOiJIUzI1Ni...
```

#### Success Response (`200 OK`)
```json
{
  "success": true,
  "message": "User profile retrieved successfully",
  "data": {
    "id": "9b1deb4d-3b7d-4bad-9bdd-2b0d7b3dcb6d",
    "name": "Jane Doe",
    "email": "jane@example.com",
    "gender": "male",
    "is_verified": true,
    "created_at": "2026-08-10T11:00:00Z"
  },
  "error": null
}
```

---

### 9. Update User Profile
- **Endpoint**: `PATCH /api/v1/user/profile`
- **Auth Required**: Yes (`Authorization: Bearer <access_token>`)
- **Description**: Partially updates profile attributes. Only provided attributes are updated.

#### Request Body
```json
{
  "gender": "female"
}
```

#### Success Response (`200 OK`)
```json
{
  "success": true,
  "message": "User profile updated successfully",
  "data": {
    "id": "9b1deb4d-3b7d-4bad-9bdd-2b0d7b3dcb6d",
    "name": "Jane Doe",
    "email": "jane@example.com",
    "gender": "female",
    "is_verified": true,
    "created_at": "2026-08-10T11:00:00Z"
  },
  "error": null
}
```
