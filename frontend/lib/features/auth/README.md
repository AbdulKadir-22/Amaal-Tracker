# Authentication Feature (End-to-End Documentation)

This directory contains the feature-first implementation of the **Authentication & Onboarding system** for the **Amaal Tracker** application. It follows Clean Architecture principles divided into `presentation`, `domain`, and `data` layers, with Riverpod for state management, Hive for offline caching, and Flutter Secure Storage for token persistence.

---

## Table of Contents
1. [Architectural Overview](#architectural-overview)
2. [End-to-End Authentication Flows](#end-to-end-authentication-flows)
   - [1. App Launch & Initial Session Check](#1-app-launch--initial-session-check)
   - [2. User Registration (Sign Up) & Email OTP Verification](#2-user-registration-sign-up--email-otp-verification)
   - [3. User Login (Email/Password & Google OAuth)](#3-user-login-emailpassword--google-oauth)
   - [4. Profile Completion (Gender Selection)](#4-profile-completion-gender-selection)
   - [5. Password Reset Flow](#5-password-reset-flow)
   - [6. Logout & Session Invalidation](#6-logout--session-invalidation)
   - [7. Offline Session & Account Separation](#7-offline-session--account-separation)
   - [8. Guest Mode (Skip Signup) Flow](#8-guest-mode-skip-signup-flow)
3. [Offline-First Architecture & Sync Strategy](#offline-first-architecture--sync-strategy)
4. [Token Storage & Security](#token-storage--security)
5. [Guest Mode Storage Keys](#storage-keys-for-guest-mode)
6. [Layer Structure & Key Files](#layer-structure--key-files)

---

## Architectural Overview

```
                          ┌──────────────────────────┐
                          │    UI / Screen Layer     │
                          │ (Splash, Login, Signup)  │
                          └─────────────┬────────────┘
                                        │
                                        ▼
                          ┌──────────────────────────┐
                          │    AuthNotifier State    │
                          │ (AuthState StateNotifier)│
                          └─────────────┬────────────┘
                                        │
                                        ▼
                          ┌──────────────────────────┐
                          │     Use Cases (Domain)   │
                          │(LoginUseCase, SignUp...) │
                          └─────────────┬────────────┘
                                        │
                                        ▼
                          ┌──────────────────────────┐
                          │  AuthRepository (Data)   │
                          └──────┬────────────┬──────┘
                                 │            │
                 ┌───────────────┘            └───────────────┐
                 ▼                                            ▼
   ┌──────────────────────────┐                 ┌──────────────────────────┐
   │ ApiAuthRemoteDataSource  │                 │ HiveAuthLocalDataSource  │
   │    & TokenStorage        │                 │  & SyncService Queue     │
   └──────────────────────────┘                 └──────────────────────────┘
```

The authentication module relies on a single source of truth managed by `AuthNotifier` (`AuthState`). It maintains one of the following states:
- **`AuthInitial`**: Uninitialized auth state.
- **`AuthLoading`**: Async operation in progress.
- **`AuthAuthenticated(UserEntity user, ...)`**: User actively logged in with verified tokens.
- **`AuthGuest(String name, Gender? gender, bool isComplete)`**: Guest session active with purely local persistence.
- **`AuthUnauthenticated`**: User logged out or session invalid.
- **`AuthError(String message)`**: Error during authentication action.

---

## End-to-End Authentication Flows

### 1. App Launch & Initial Session Check
```
App Launch ──> SplashScreen ──> AuthNotifier.checkExistingSession()
                                        │
                       ┌────────────────┴────────────────┐
                       ▼                                 ▼
             Has Token & Cached User?             No Token or No User
                       │                                 │
            ┌──────────┴──────────┐                      ▼
            ▼                     ▼                WelcomeScreen
     Gender Complete?       Gender Missing?
            │                     │
            ▼                     ▼
       HomeScreen        ChooseGenderScreen
```
1. `SplashScreen` runs initial logo animations while calling `checkExistingSession()`.
2. `AuthRepositoryImpl.checkExistingSession()` queries `TokenStorage.hasSession()` and `AuthLocalDataSource.getUser()`.
3. If both tokens and cached user exist:
   - If device is online, profile is silently refreshed in the background.
   - `AuthNotifier` emits `AuthAuthenticated(user)`.
   - `SplashScreen` checks `user.gender`:
     - If gender is present $\rightarrow$ Routes to `/home`.
     - If gender is empty/null $\rightarrow$ Routes to `/choose-gender`.
4. If no tokens or no local user exist:
   - `AuthNotifier` emits `AuthUnauthenticated`.
   - `SplashScreen` routes to `/welcome`.

---

### 2. User Registration (Sign Up) & Email OTP Verification
1. User enters name, email, password, and confirm password on `SignupScreen`.
2. `SignUpUseCase` invokes `ApiAuthRemoteDataSource.signUp(...)` (`POST /auth/register`).
3. On successful registration response:
   - Screen pushes `EmailVerificationScreen` with the user's email.
4. User enters 6-digit OTP code received via email:
   - `VerifyEmailUseCase` invokes `ApiAuthRemoteDataSource.verifyEmail(...)` (`POST /auth/verify-otp`).
   - Server returns JWT access and refresh tokens.
   - `TokenStorage.saveTokens(...)` persists tokens securely.
   - User profile is fetched and saved to local Hive storage (`HiveAuthLocalDataSource.saveUser`).
   - Router navigates user to `ChooseGenderScreen`.

---

### 3. User Login (Email/Password & Google OAuth)
- **Email/Password**:
  1. `LoginScreen` calls `AuthNotifier.login(email, password)`.
  2. `LoginUseCase` calls `ApiAuthRemoteDataSource.login(...)` (`POST /auth/login`).
  3. Tokens are saved in secure storage, and user profile is cached in Hive.
  4. After successful state transition to `AuthAuthenticated`:
     - If `user.gender` is set $\rightarrow$ Routes to `/home`.
     - If `user.gender` is missing $\rightarrow$ Routes to `/choose-gender`.

- **Google OAuth**:
  1. User clicks "Continue with Google" on `LoginScreen` or `SignupScreen`.
  2. Supabase OAuth browser popup initiates (`signInWithOAuth(OAuthProvider.google)`).
  3. Supabase access token is exchanged with API (`POST /auth/oauth`).
  4. Tokens & profile are saved locally; user is routed based on gender completion.

---

### 4. Profile Completion (Gender Selection)
1. `ChooseGenderScreen` displays male and female selection cards.
2. User selects gender and taps "Continue".
3. `CompleteProfileUseCase` updates profile via `AuthRepository.completeProfile(gender)`:
   - **Online**: Calls `PATCH /user/profile` and updates Hive cache.
   - **Offline**: Immediately updates Hive cache and enqueues an `UPDATE_PROFILE` sync action in `SyncService`.
4. Router navigates user to `/home`.

---

### 5. Password Reset Flow
1. User enters email on `ForgotPasswordScreen` $\rightarrow$ calls `POST /auth/forgot-password`.
2. App navigates to `EmailVerificationScreen` with `isPasswordReset: true`.
3. User verifies 6-digit OTP code $\rightarrow$ `POST /auth/verify-otp` returns a `reset_token` saved via `TokenStorage.saveResetToken`.
4. User enters new password on `ResetPasswordScreen` $\rightarrow$ calls `POST /auth/reset-password` with `reset_token`.
5. On success, `TokenStorage` clears the reset token and user is taken to `PasswordResetSuccessScreen`.

---

### 6. Logout & Session Invalidation
1. Triggered via Settings screen or Drawer sidebar.
2. `AuthNotifier.logout()` executes:
   - `TokenStorage.clearTokens()` deletes `access_token`, `refresh_token`, and `reset_token`.
   - `AuthLocalDataSource.clearAuthSession()` deletes cached user profile and clears pending sync items belonging to that user.
   - It **preserves** all local ibadah data (salah, habits, journal, zikr, quran, and dua).
   - State becomes `AuthUnauthenticated`.
3. GoRouter navigates to `/welcome` and resets navigation stack.

---

### 7. Offline Session & Account Separation

#### What Logs a User Out (Strictly)
- Explicit user logout via Settings or Sidebar.
- Definitive server credential rejection: HTTP 401/403 from `/auth/refresh` signaling that the refresh token is revoked, invalid, or expired (`AuthRejectedException`).

#### What Does NOT Log a User Out
- Network offline condition, no connection, DNS failure, connection timeouts, or connection refused.
- Backend server 5xx errors (500, 502, 503, 504).
- Malformed responses or transient server errors.
- 401 on an API request followed by a refresh attempt failing due to network downtime. The expired access token is kept locally, and the user stays logged in while local features function uninterrupted.

#### Everything Cached for Offline
- The user profile (name, email, gender, date of birth, country, verification status) is cached in Hive `user_box`.
- Stale-while-revalidate: remote data silently updates the cache in the background when online without blocking startup or showing disruptive spinners.
- Local edits are optimistic: written to Hive immediately and queued in `SyncService` if offline. Subsequent edits coalesce so latest values win.

#### Logout vs. Guest Separation
- Guest mode reads **only** from the guest profile store (`StorageKeys.guestName`, `guestGender`, `isGuest`, `isGuestComplete`) and **never** falls back to cached authenticated profile data.
- When an authenticated user logs out and then taps "Skip Signup", no old email or name is leaked.
- Logging into a different account cleanly overwrites the user cache with no mixed fields.

---

### 8. Guest Mode (Skip Signup) Flow
```
WelcomeScreen ──["Skip Signup"]──> GuestNameModal (name input)
                                           │
                                           ▼
                                  ChooseGenderScreen
                                           │
                                           ▼
                           PermissionOnboarding / HomeScreen
```
1. **Name Modal**:
   - User taps "Skip Signup" on `WelcomeScreen`.
   - `GuestNameModal` collects trimmed name (2–40 characters, Unicode/Arabic/Urdu supported).
   - Calling `startGuestSession(name)` saves `guest_name` in Hive `user_box` with `is_guest: true`, `is_guest_complete: false`.
2. **Gender Selection**:
   - Router navigates to `ChooseGenderScreen` with `isGuest: true`.
   - On confirmation, `completeGuestProfile(gender)` sets `guest_gender` and `is_guest_complete: true`.
   - Does **not** call any remote API endpoints or enqueue sync items.
   - Navigates to `/home` (clearing auth stack) or `/permission-onboarding` if first launch.
3. **Session Bootstrap**:
   - On app restart, `SplashScreen` calls `checkExistingSession()`.
   - If a complete guest profile is found, the app boots directly into `/home`.
   - If partial (name saved, gender missing), it resumes at `/choose-gender`.
4. **Data Isolation & Upgrade**:
   - Guests never store tokens in Flutter Secure Storage.
   - `SyncService` is guarded: offline sync queue and network requests are bypassed for guests.
   - When a guest subsequently logs in or signs up, the guest flags are cleared while preserving all local ibadah logs (salah, habits, journal, zikr, quran).

---

## Storage Keys for Guest Mode
- `StorageKeys.guestName`: `'guest_name'`
- `StorageKeys.guestGender`: `'guest_gender'`
- `StorageKeys.isGuest`: `'is_guest'`
- `StorageKeys.isGuestComplete`: `'is_guest_complete'`

---

## Offline-First Architecture & Sync Strategy

- **Hive Storage**: User profile JSON is stored locally in Hive (`HiveStorageService`). Upon offline boot or network drops, the application continues to run seamlessly using cached user entity data.
- **Sync Queue**: When profile edits occur while offline, actions are added to `SyncService` queue (`PendingSyncItem`). When connectivity is restored, `SyncService` automatically processes pending requests to synchronize with the backend.

---

## Token Storage & Security

- **Storage**: Uses `FlutterSecureStorage` under `TokenStorage` (`lib/core/storage/token_storage.dart`).
- **Keys**:
  - `access_token`: Short-lived JWT authorization token attached to HTTP requests.
  - `refresh_token`: Long-lived token used by `ApiClient` to refresh expired access tokens.
  - `reset_token`: Temporary token used strictly during password reset verification.

---

## Layer Structure & Key Files

```
features/auth/
├── data/
│   ├── datasources/
│   │   ├── api_auth_remote_datasource.dart # API & Supabase OAuth calls
│   │   ├── auth_local_datasource.dart     # Hive storage interface & implementation
│   │   └── auth_remote_datasource.dart    # Data source contract
│   ├── models/
│   │   └── user_model.dart                # JSON serialization model extending UserEntity
│   └── repositories/
│       └── auth_repository_impl.dart      # Orchestrates local/remote datasources & sync
├── domain/
│   ├── entities/
│   │   ├── guest_profile_entity.dart      # Guest domain entity (name, gender, completion)
│   │   └── user_entity.dart               # Core domain entity (User)
│   ├── repositories/
│   │   └── auth_repository.dart           # Repository interface contract
│   └── usecases/
│       ├── complete_guest_profile_usecase.dart
│       ├── complete_profile_usecase.dart
│       ├── login_usecase.dart
│       ├── request_password_reset_usecase.dart
│       ├── resend_verification_code_usecase.dart
│       ├── reset_password_usecase.dart
│       ├── save_guest_name_usecase.dart
│       ├── signup_usecase.dart
│       ├── social_login_usecase.dart
│       └── verify_email_usecase.dart
└── presentation/
    ├── providers/
    │   └── auth_state_provider.dart       # Riverpod AuthNotifier & AuthState definitions
    ├── screens/
    │   ├── choose_gender_screen.dart
    │   ├── email_verification_screen.dart
    │   ├── forgot_password_screen.dart
    │   ├── login_screen.dart
    │   ├── password_reset_success_screen.dart
    │   ├── reset_password_screen.dart
    │   ├── signup_screen.dart
    │   ├── splash_screen.dart
    │   └── welcome_screen.dart
    └── widgets/
        ├── gender_selection_card.dart
        └── guest_name_modal.dart
```
