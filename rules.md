# Amaal Tracker — Project Rules

> **Read this before writing a single line of code.**
> These rules define how the repository is organised, how work is reused (never duplicated), and what
> has already been built. They apply to humans and AI agents alike.
> Detailed frontend guides live in [`frontend/docs/folder_structure.md`](frontend/docs/folder_structure.md)
> and [`frontend/docs/coding_practices.md`](frontend/docs/coding_practices.md).

---

## 0. What This Application Does (100 words)

Amaal Tracker is an offline-first Islamic worship companion for daily ibadah. It guides a Muslim
through the five daily prayers with per-prayer status logging, components (fard, sunnah, qadha),
streaks and monthly calendars; a dua library of categories, search, bookmarks, favourites, recitation
counts and user-created duas; a Qibla compass; and a home dashboard showing Hijri date, prayer
progress and daily ibadah tiles. Ramadan and menstrual-cycle modes re-theme and adapt the experience.
Authentication covers email/password, Google OAuth, OTP verification and password reset. Data is
stored locally (Hive/SQLite) first and synced to a FastAPI + PostgreSQL backend when online. Flutter
frontend, React admin.

---

## 1. Repository Structure

```
Amaal-Tracker/
├── frontend/              # Flutter app (Android, iOS, Web, Desktop)
├── backend/               # FastAPI service — auth, user profile, OTP email
├── admin/                 # React + Vite admin dashboard (early scaffold)
├── docs/                  # PRD and design references (PDFs in docs/Designs/)
├── .github/workflows/     # CI: one workflow per workspace
├── rules.md               # ← this file
└── README.md
```

| Rule | Detail |
| --- | --- |
| **One workspace, one tool** | Flutter code only in `frontend/`, Python only in `backend/`, JS/JSX only in `admin/`. Never mix. |
| **Docs live with their owner** | Deep architecture notes go in `frontend/docs/` or `backend/docs/`. Only cross-cutting documents belong in the root `docs/`. |
| **Every workspace is self-contained** | Install, run, test and lint from inside the workspace folder. |
| **CI is path-scoped** | Touching `frontend/**` runs only the Flutter job, and so on. Keep it that way. |

---

## 2. Frontend Folder Structure (`frontend/lib/`)

The Flutter app is **feature-first Clean Architecture** with **Riverpod** state and **offline-first** storage.

```
lib/
├── main.dart              # Entry — init Hive, dotenv, Supabase, SharedPreferences → ProviderScope
├── app/                   # App shell configured once
│   ├── app.dart           #   MaterialApp.router
│   ├── di/providers.dart  #   Root infra providers (connectivity, storage, sync)
│   ├── router/            #   GoRouter config + route_names.dart
│   ├── theme/             #   app_colors.dart · app_theme.dart · app_typography.dart · app_spacing.dart
│   ├── widgets/           #   app-shell widgets mounted around the router (day rollover)
│   └── localization/      #   app_strings_localized.dart
├── core/                  # Feature-agnostic infrastructure (never imports features/)
│   ├── network/           #   api_client.dart · connectivity_service.dart
│   ├── storage/           #   hive_storage_service.dart · preference_service.dart · token_storage.dart
│   ├── sync/              #   sync_service.dart · pending_sync_item.dart
│   ├── location/          #   location_service.dart — one permission flow for Qibla + prayer times
│   ├── time/              #   day_rollover.dart — local-midnight day boundary
│   ├── utils/             #   date_time_formatter.dart — shared hh:mm AM/PM formatting
│   └── widgets/           #   Generic reusable UI (18 files, incl. navigation/)
├── constants/             # Every static value — nothing hardcoded elsewhere
│   ├── app/app_strings.dart
│   ├── assets/icon_assets.dart · image_assets.dart
│   ├── enums/app_language.dart · gender.dart
│   └── storage/storage_keys.dart
└── features/              # One folder per product feature
    └── <feature>/
        ├── data/          #   datasources/ · models/ · repositories/
        ├── domain/        #   entities/ · repositories/ (abstract) · usecases/
        └── presentation/  #   providers/ · screens/ · widgets/
```

Feature modules present today: `auth`, `home`, `salah`, `dua`, `qibla`, `daily_habits`, `nawafil`,
`quran`, `self_reflection`, `zikr`. Most carry all three layers; `home` and `qibla` are intentionally
thinner — see §6.4 before "fixing" them.

---

## 3. Non-Negotiable Rules

### 3.1 Nothing is hardcoded — ever

Every colour, string, asset path, key, route and spacing value already has a home. **Use the constant.**

| Do NOT write | Use instead | Defined in |
| --- | --- | --- |
| `Color(0xFF02291B)` | `AppColors.primaryDark` | `app/theme/app_colors.dart` |
| `'Enter your email'` | `localized.emailLabel` | `app/localization/app_strings_localized.dart` |
| `'assets/icons/google.svg'` | `IconAssets.googleSvg` | `constants/assets/icon_assets.dart` |
| `'assets/images/splash-bg.webp'` | `ImageAssets.splashBg` | `constants/assets/image_assets.dart` |
| `'selected_language'` | `StorageKeys.selectedLanguage` | `constants/storage/storage_keys.dart` |
| `'/dua/detail'` | `RouteNames.duaDetailPath` | `app/router/route_names.dart` |
| `EdgeInsets.all(16)` | `AppSpacing.md` | `app/theme/app_spacing.dart` |
| ad-hoc `TextStyle(...)` | `AppTypography.*` / `Theme.of(context)` | `app/theme/app_typography.dart` |

```dart
// ✅ CORRECT
Container(color: AppColors.primaryDark, padding: EdgeInsets.all(AppSpacing.md));
Text(localized.welcomeBack, style: AppTypography.headline);
context.pushNamed(RouteNames.duaDetail, extra: {'duaId': id});

// ❌ WRONG — will be rejected in review
Container(color: Color(0xFF02291B), padding: EdgeInsets.all(16));
Text('Welcome back');
context.push('/dua/detail');
```

**Localization**: UI text comes from `LocalizedStrings`, selected by `AppLanguage`
(`en`, `ar`, `ur`, `hi` — `ar` and `ur` are RTL). Adding a user-visible string means adding the field
to `LocalizedStrings` **and** a translation for all four languages. Only non-translatable values
(app name, tagline) belong in `AppStrings`.

**Adding a new asset**: drop the file in `assets/<folder>/` → register the *directory* in
`pubspec.yaml` → add a `static const String` to `IconAssets`/`ImageAssets` → use the constant.

### 3.2 Reuse before you create

Search in this order, and stop at the first hit:

1. `constants/` — values, paths, keys, enums
2. `app/theme/` — colours, typography, spacing
3. `core/widgets/` — 18 generic components (`AppButton`, `AppTextField`, `AuthPrimaryButton`, `CountdownTimerText`, …)
4. `core/network/`, `core/storage/`, `core/sync/` — infrastructure
5. The current feature's `presentation/widgets/`
6. `*_shared/` folders shared between sibling sub-features

If a widget in one feature is needed by a second feature, **move** it to `core/widgets/` and update
imports. Never copy-paste. Never create a near-duplicate.

### 3.3 Dependency direction (one way only)

```
presentation  →  domain  ←  data
      │                      │
      └──────→ core ←────────┘
                 ↑
             constants
```

| From | May import |
| --- | --- |
| `presentation/` | `domain/`, `core/`, `constants/`, `app/` |
| `data/` | `domain/`, `core/`, `constants/` |
| `domain/` | `constants/` only — **pure Dart, no Flutter, no packages** |
| `core/` | `constants/` and packages — **never `features/`** |
| `constants/` | nothing from the project |

Imports: **package imports** (`package:amaal_tracker/...`) across layers, **relative imports** inside
the same feature layer.

### 3.4 Layer contracts

- **Entity** (`domain/entities/`): `final` fields, `const` constructor, `copyWith`. No JSON/Hive code.
- **Model** (`data/models/`): `extends` the entity and owns all serialization (`fromJson`, `toJson`, `fromHive`, `toHive`).
- **Use case** (`domain/usecases/`): one class, one `call()`/`execute()`, repository injected via constructor.
- **Repository**: abstract contract in `domain/`, implementation in `data/` that coordinates datasources.
- **Provider wiring** in `presentation/providers/*_provider.dart`: datasource → repository → usecases → `StateNotifierProvider`.
- **State**: sealed-style `Initial / Loading / Loaded / Error` classes; errors caught in the notifier and emitted as state, never thrown at the widget.

### 3.5 Offline-first

1. Writes hit local storage (Hive / SQLite) first, always.
2. Unsynced records carry a `syncStatus` (`pending`, `synced`, `failed`).
3. `SyncService` listens to connectivity and flushes `PendingSyncItem`s when back online.
4. Remote datasources are optional — a feature may ship local-only and add sync without touching `domain/` or `presentation/`.
5. Conflicts resolve last-write-wins on `updatedAt`.

### 3.6 Zero dead code

No unused imports, variables, parameters, files, constants or enum values. No commented-out code, no
orphan widgets, no "TODO" without an action. Before every commit:

```bash
cd frontend && dart analyze && dart fix --apply && flutter test
```

> **Known violation to clear** (recorded 2026-10-02):
> `frontend/assets/data/dua_of_the_day.json` is never loaded — the Home "Dua of the Day" card reads
> from `assets/db/dua.db` instead. Delete it or wire it up; do not let it spread.
> (The earlier orphaned Home files — `home_placeholder_screen.dart`, `today_ibadah_grid.dart`,
> `ibadah_tile.dart` — and the fake `DailyProgressModel` were deleted on 2026-10-02.)

### 3.7 Naming

| Item | Convention | Example |
| --- | --- | --- |
| Feature folder | `snake_case`, singular | `dua/`, `salah/` |
| Entity / Model | `*_entity.dart` / `*_model.dart` | `dua_entity.dart` |
| Repository | `*_repository.dart` / `*_repository_impl.dart` | `dua_repository_impl.dart` |
| Datasource | `*_local_datasource.dart` / `*_remote_datasource.dart` | `dua_local_datasource.dart` |
| Use case | `*_usecase.dart` | `calculate_streak_usecase.dart` |
| Provider / Screen / Widget | `*_provider.dart` / `*_screen.dart` / descriptive | `dua_list_screen.dart` |
| Classes | `PascalCase` | `DuaDetailScreen` |
| Constants | `camelCase` statics | `duaDetailPath` |

---

## 4. Backend Rules (`backend/`)

Strict unidirectional flow — **router → service → repository → model**:

```
[ Router ]      validate with Pydantic, inject deps, wrap response — NO business logic
[ Service ]     domain logic, hashing, tokens, email — NO SQL
[ Repository ]  SQLAlchemy AsyncSession queries — NO business logic
[ Model ]       SQLAlchemy 2.0 DeclarativeBase tables
```

- Every response uses the shared envelope: `{ success, message, data, error }`.
- Domain exceptions are raised in services and formatted centrally by `core/middleware.py`.
- Secrets, DB URLs and API keys come from `.env` via `core/config.py` — never from literals.
- New features get their own folder under `app/features/<name>/` with the same six files
  (`router`, `service`, `repository`, `models`, `schemas`, `dependencies`).

---

## 5. Admin Rules (`admin/`)

- React 19 + Vite, ESLint enforced in CI (`npm run lint && npm run build`).
- Currently a scaffold (single `App.jsx`) — no feature structure is prescribed until the first real
  admin feature lands; at that point mirror the backend's feature-first split.

---

## 6. What Is Completed

### 6.1 Totals

| Metric | Count |
| --- | --- |
| Product feature modules | **10** (5 implemented, 5 stubbed) |
| Screen files | **29** — 21 implemented, 8 "coming soon" placeholders |
| Screens wired to the router | **29** across **32 `GoRoute` entries** in **5** tab branches |
| Reusable widgets | **68** (18 in `core/widgets/`, 50 feature-level) |
| Data models | **10** |
| Use cases | **9** |
| Provider files | **9** (8 feature-level + 1 root DI) |
| Dart files in `lib/` | **171** |
| Frontend tests | **12** test files |
| Backend features / endpoints | **2** (`auth`, `user`) / **9** REST endpoints |
| Supported languages | **4** — English, Arabic, Urdu, Hindi (RTL: ar, ur) |

### 6.2 Frontend features

| Feature | Screens | Status | What works |
| --- | --- | --- | --- |
| **auth** | 9 | ✅ Complete | Splash, welcome, login, signup, email OTP verification, forgot/reset password, reset success, gender selection. Social login buttons, password strength/match indicators, unverified-account modal, countdown timer. Wired to the FastAPI backend with a mock fallback. |
| **home** | 2 + 3 stubs | ✅ Core complete | Dashboard with Hijri + Gregorian date, real salah times for the device location, daily progress (completed / 5 and streak) derived from the logged prayers, dua of the day, ibadah tiles, Ramadan progress, menstrual banner and mode screen, background theming. Notifications & settings are stubs. Prayer times come from `adhan` via `LocationService`, and a day rolls over at local midnight. |
| **salah** | 4 | ✅ Complete | Real prayer times via the `adhan` package persisted to Hive; five-prayer logging with per-prayer components (fard/sunnah/qadha rakat, jamaah vs alone), statuses (completed/qadha/missed/exempted), reminder toggles, streak engine (current + longest), monthly calendar with legend and summary, prayer history with filters and stats, period (menstrual) mode that locks logging. Open stubs: "Salah Insights" and sharing on the calendar screen, and the Overview "Qadha" quick action is a no-op. |
| **dua** | 5 | ✅ Complete | Categories (all + popular + recently read), dua list with SQL search and sort, dua detail with Arabic/transliteration/translation/reference and prev-next navigation, bookmarks, favourites, recitation counter with streak and last-recited stats, "My Duas" tabs (bookmarks / favourites / custom), and full create-edit-delete of custom duas with tags, reminder time and save-target selection. Ships a seeded SQLite database (`assets/db/dua.db`, 3 categories / 5 duas) copied from assets on first run. Open stubs: reminder notifications are not scheduled, and edit-list-mode / sort-custom-duas are placeholder SnackBars. |
| **qibla** | 1 | ✅ Complete | Live compass (flutter_compass) with Qibla bearing (great-circle calculation, unit-tested), location card (geolocator) and info card. |
| **daily_habits** | 1 | 🚧 Placeholder | Tab route exists; planned as the Progress hub. |
| **nawafil** | 1 | 🚧 Placeholder | Optional/voluntary prayers tracker. |
| **quran** | 1 | 🚧 Placeholder | Planned recitation progress, bookmarks and Surah goals. |
| **self_reflection** | 1 | 🚧 Placeholder | Planned daily reflection journal. |
| **zikr** | 1 | 🚧 Placeholder | Planned zikr counter. |

**Bottom navigation tabs (5):** Home · Namaz (Salah) · Dua · Progress · Profile.

### 6.3 Backend

- `auth` — register, login, Supabase Google OAuth, send OTP, verify OTP, forgot password, reset password (7 endpoints).
- `user` — get profile, update profile (2 endpoints).
- Security: bcrypt password hashing, 30-minute access JWTs + 30-day refresh JWTs, bcrypt-hashed 6-digit OTPs with constant-time compare and 60-second rate limiting, server-side Supabase token verification.
- Deployed as a container (Dockerfile + `wrangler.jsonc` worker entrypoint), Alembic migrations in place.

### 6.4 Layer depth — where reality differs from the template

`auth`, `salah` and `dua` carry the full `data/ domain/ presentation/` stack. Two features are
deliberately thin and should **not** be "completed" for symmetry's sake:

- **`home`** has `data/models` + `presentation/` only (no domain layer, no datasource) — its state
  provider composes other features' data plus temporary mocks.
- **`qibla`** is `presentation/` + `utils/` only — bearing is a pure function with no persistence.

Add a domain layer to either only when a real rule or contract appears.

### 6.5 Not built yet

Profile/settings content, notifications, fasting tracker, Quran, Nawafil, Zikr, self-reflection,
salah insights & sharing, scheduled dua reminder notifications, admin dashboard features, remote
sync for the local-only features (home, salah, dua), and push notifications.

---

## 7. Definition of Done

A change is finished only when **all** of these are true:

- [ ] No hardcoded colour, string, asset path, storage key, route or spacing value (see §3.1).
- [ ] Existing constants, widgets and utilities reused — nothing duplicated.
- [ ] Layers respected (§3.3); `domain/` is still pure Dart.
- [ ] New routes added to both `app_router.dart` and `route_names.dart`.
- [ ] New strings added for all four languages; new assets registered in `pubspec.yaml` + a constant class.
- [ ] Writes are offline-first (§3.5).
- [ ] `dart analyze` clean, `flutter test` green, no dead code.
- [ ] Backend changes follow router → service → repository → model with the standard envelope.

---

*Last updated: 2026-10-02 · Branch: `dua`*
