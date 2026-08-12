# Amaal Tracker — Folder & File Structure Guide

> **Architecture**: Feature-first Clean Architecture  
> **State Management**: Riverpod (StateNotifier)  
> **Strategy**: Offline-First (Hive → Supabase sync)

---

## Root Layout

```
lib/
├── main.dart                  # App entry — init Hive, Supabase, dotenv, run ProviderScope
├── app/                       # App-level config (theme, router, DI, localization)
├── core/                      # Feature-agnostic shared infrastructure
├── constants/                 # All static values, asset paths, enums, keys
└── features/                  # Every product feature lives here
```

---

## 1. `app/` — Application Shell

Houses everything that configures the running app **once**. Nothing feature-specific belongs here.

```
app/
├── app.dart                   # MaterialApp.router — consumes theme + router
├── di/
│   └── providers.dart         # Root-level Riverpod providers (Connectivity, NetworkInfo,
│                              #   LocalStorageService, SyncService)
├── router/
│   └── app_router.dart        # GoRouter config — all route definitions
├── theme/
│   ├── app_colors.dart        # Color palette constants (primary green, accent gold, etc.)
│   └── app_theme.dart         # ThemeData for light & dark modes
└── localization/              # ARB files when i18n is added (app_en.arb, app_ar.arb, …)
```

### Rules

| Rule | Detail |
|------|--------|
| **One `app.dart`** | Only `MaterialApp.router` setup. No business logic. |
| **Router owns all routes** | Every new screen gets a `GoRoute` entry in `app_router.dart`. |
| **DI stays flat** | `providers.dart` only holds infra-level providers (network, storage, sync). Feature providers live inside their own feature's `presentation/providers/`. |
| **Theme is the single source** | Colors in `app_colors.dart`, assembled into `ThemeData` in `app_theme.dart`. Screens read from `Theme.of(context)` — never hardcode color values. |

---

## 2. `core/` — Shared Infrastructure

Cross-cutting code that **any** feature may use but that is **not** tied to a specific feature.

```
core/
├── network/
│   └── network_info.dart          # Connectivity check via connectivity_plus
├── storage/
│   └── local_storage_service.dart # SharedPreferences wrapper (simple key-value)
├── sync/
│   └── sync_service.dart          # Offline→Online sync orchestrator
└── widgets/                       # Truly generic UI components
    ├── app_button.dart            # Primary/outlined button with loading state
    ├── app_text_field.dart        # Labeled text input with validation
    └── app_scaffold.dart          # Scaffold wrapper with optional mosque background
```

### Rules

| Rule | Detail |
|------|--------|
| **No feature imports** | `core/` must **never** import from `features/`. Dependency flows one way: features → core. |
| **Reuse before creating** | Before writing a new widget or utility, check if one already exists here. |
| **Generic only** | If a widget is used by only one feature, it belongs in that feature's `presentation/widgets/`. Promote to `core/widgets/` only when a second feature needs it. |

---

## 3. `constants/` — Static Values

Every magic string, asset path, storage key, and enum lives here. **Nothing is hardcoded inline.**

```
constants/
├── app_constants.dart             # App name, version — top-level barrel
├── app/                           # (reserved for app_strings, app_numbers, app_durations, etc.)
├── assets/
│   ├── icon_assets.dart           # All icon paths via _basePath pattern
│   └── image_assets.dart          # All image/background paths
├── enums/
│   ├── app_language.dart          # en, ar, ur, hi
│   └── gender.dart                # male, female
└── storage/
    └── storage_keys.dart          # SharedPreferences / Hive / SecureStorage key strings
```

### The `_basePath` Pattern

Every asset class uses a **private base path** so the directory is defined once:

```dart
class IconAssets {
  static const String _basePath = 'assets/icons';

  static const String google = '$_basePath/google.svg';
  static const String apple  = '$_basePath/apple.svg';
  // ...
}
```

### Rules

| Rule | Detail |
|------|--------|
| **One constant, one place** | A value like `'amaals'` (Hive box name) appears in `storage_keys.dart` and **nowhere else**. |
| **Add, don't scatter** | When you add a new asset file, immediately add its constant to `icon_assets.dart` or `image_assets.dart`. |
| **Enums over strings** | Prefer typed enums (`AppLanguage.english`) over raw strings (`'en'`). |

---

## 4. `features/` — The Heart of the App

Each feature is a **self-contained module** following the **domain → data → presentation** layering.

```
features/
├── auth/
│   ├── data/
│   │   ├── datasources/
│   │   │   └── auth_remote_datasource.dart
│   │   ├── models/
│   │   │   └── user_model.dart
│   │   └── repositories/
│   │       └── auth_repository_impl.dart
│   ├── domain/
│   │   ├── entities/
│   │   │   └── user_entity.dart
│   │   ├── repositories/
│   │   │   └── auth_repository.dart           # abstract contract
│   │   └── usecases/
│   │       └── signup_usecase.dart
│   └── presentation/
│       ├── providers/
│       │   ├── auth_provider.dart
│       │   └── otp_timer_provider.dart
│       ├── screens/
│       │   ├── login_screen.dart
│       │   ├── signup_screen.dart
│       │   └── ...
│       └── widgets/
│           ├── social_login_buttons.dart
│           └── password_strength_indicator.dart
│
└── home/
    ├── data/
    │   ├── datasources/
    │   │   └── home_local_datasource.dart      # Hive-based (offline-first)
    │   ├── models/
    │   │   └── amaal_model.dart
    │   └── repositories/
    │       └── home_repository_impl.dart
    ├── domain/
    │   ├── entities/
    │   │   └── amaal_entity.dart
    │   ├── repositories/
    │   │   └── home_repository.dart
    │   └── usecases/
    │       ├── get_amaals_usecase.dart
    │       ├── add_amaal_usecase.dart
    │       ├── update_amaal_usecase.dart
    │       └── delete_amaal_usecase.dart
    └── presentation/
        ├── providers/
        │   └── home_provider.dart
        ├── screens/
        │   └── home_screen.dart
        └── widgets/
            ├── amaal_list_item.dart
            └── amaal_stats_card.dart
```

---

## 5. The Three Layers — Explained

### 5.1 Domain (innermost — no dependencies on Flutter/packages)

| Folder | Contains | Purpose |
|--------|----------|---------|
| `entities/` | Plain Dart classes | Pure business objects. **No** `fromJson`, **no** Hive annotations. |
| `repositories/` | Abstract classes | Contracts that define **what** the feature can do, not **how**. |
| `usecases/` | Single-responsibility classes | One public `call()` method. Receives a repository via constructor. |

**Entity example** — `amaal_entity.dart`:
```dart
class AmaalEntity {
  final String id;
  final String name;
  final String category;
  final bool isCompleted;
  final DateTime date;
  // ...
  const AmaalEntity({ required this.id, ... });
  AmaalEntity copyWith({ ... }) { ... }
}
```

**Repository contract** — `home_repository.dart`:
```dart
abstract class HomeRepository {
  Future<List<AmaalEntity>> getAmaals(DateTime date);
  Future<AmaalEntity> addAmaal(AmaalEntity amaal);
  Future<AmaalEntity> updateAmaal(AmaalEntity amaal);
  Future<void> deleteAmaal(String id);
}
```

**Use case** — `get_amaals_usecase.dart`:
```dart
class GetAmaalsUsecase {
  final HomeRepository repository;
  GetAmaalsUsecase(this.repository);

  Future<List<AmaalEntity>> call(DateTime date) {
    return repository.getAmaals(date);
  }
}
```

### 5.2 Data (implements domain contracts)

| Folder | Contains | Purpose |
|--------|----------|---------|
| `datasources/` | `*_local_datasource.dart`, `*_remote_datasource.dart` | Raw I/O — Hive, Supabase, HTTP. |
| `models/` | Classes extending entities | Adds `fromJson`/`toJson`/`fromHive`/`toHive`. Handles serialization. |
| `repositories/` | `*_repository_impl.dart` | Implements the domain's abstract repository. Coordinates datasources. |

**Model** — extends entity, owns serialization:
```dart
class AmaalModel extends AmaalEntity {
  const AmaalModel({ required super.id, ... });

  factory AmaalModel.fromJson(Map<String, dynamic> json) { ... }
  Map<String, dynamic> toJson() { ... }
  factory AmaalModel.fromHive(Map<dynamic, dynamic> map) { ... }
  Map<String, dynamic> toHive() { ... }
}
```

### 5.3 Presentation (UI + state)

| Folder | Contains | Purpose |
|--------|----------|---------|
| `providers/` | Riverpod providers + StateNotifiers | Wires datasource → repo → usecase → StateNotifier providers. Manages UI state. |
| `screens/` | `*_screen.dart` — `ConsumerStatefulWidget` / `ConsumerWidget` | Full-page views. |
| `widgets/` | Feature-specific reusable widgets | Used **only** within this feature's screens. |

**Provider wiring pattern** inside `home_provider.dart`:
```dart
// 1. Datasource
final homeLocalDatasourceProvider = Provider((_) => HomeLocalDatasource());

// 2. Repository
final homeRepositoryProvider = Provider((ref) =>
    HomeRepositoryImpl(ref.read(homeLocalDatasourceProvider)));

// 3. Usecases
final getAmaalsUsecaseProvider = Provider((ref) =>
    GetAmaalsUsecase(ref.read(homeRepositoryProvider)));

// 4. State notifier
final homeProvider = StateNotifierProvider<HomeNotifier, HomeState>((ref) =>
    HomeNotifier(
      ref.read(getAmaalsUsecaseProvider),
      ref.read(addAmaalUsecaseProvider),
      // ...
    ));
```

---

## 6. Offline-First Strategy

The app is **local-storage-first**. Data flows through the local datasource before reaching the network.

### Storage Stack

| Technology | Used For |
|------------|----------|
| **Hive** | Structured domain data (amaals, ibadah logs). Fast, no native dependencies. |
| **SharedPreferences** (`LocalStorageService`) | Simple key-value flags (is_logged_in, selected_language, theme). |
| **Flutter Secure Storage** | Sensitive tokens (auth_token). |

### Data Flow

```
User Action
    │
    ▼
┌─────────────────────┐
│  Presentation Layer  │   Screen calls provider
│  (Provider/Notifier) │
└─────────┬───────────┘
          │
          ▼
┌─────────────────────┐
│    Use Case Layer    │   Delegates to repository
└─────────┬───────────┘
          │
          ▼
┌─────────────────────┐
│   Repository Impl    │   Decides: local first, then remote
└────┬───────────┬────┘
     │           │
     ▼           ▼
┌─────────┐ ┌──────────┐
│  LOCAL   │ │  REMOTE  │   Local = Hive  │  Remote = Supabase
│  (Hive)  │ │(Supabase)│
└─────────┘ └──────────┘
```

### Offline-First Rules

1. **Write locally first** — Every create/update/delete hits Hive immediately.
2. **Mark records dirty** — Unsynced records carry a `syncStatus` flag (`pending`, `synced`, `failed`).
3. **Sync when online** — `SyncService` listens to `connectivity_plus`. When connectivity returns, it pushes pending records to Supabase and pulls remote changes.
4. **Remote datasource is optional** — A feature can ship with **only** a local datasource (like `home` does now) and add a remote datasource later without changing domain or presentation.
5. **Conflict resolution** — Last-write-wins using `updatedAt` timestamps (server time wins on conflict).

### Adding Sync to an Existing Feature

When a feature currently has only a local datasource and needs remote sync:

```
feature/
└── data/
    ├── datasources/
    │   ├── feature_local_datasource.dart     ← already exists
    │   └── feature_remote_datasource.dart    ← ADD this
    └── repositories/
        └── feature_repository_impl.dart      ← UPDATE to coordinate both
```

The repository impl becomes the **sync coordinator**:
```dart
class FeatureRepositoryImpl implements FeatureRepository {
  final FeatureLocalDatasource _local;
  final FeatureRemoteDatasource _remote;
  final NetworkInfo _networkInfo;

  @override
  Future<Data> getData() async {
    // Always read from local
    final localData = await _local.getData();

    // If online, try to sync in background
    if (await _networkInfo.isConnected) {
      try {
        final remoteData = await _remote.getData();
        await _local.cacheData(remoteData);
        return remoteData;
      } catch (_) {
        return localData; // Fallback to local on failure
      }
    }

    return localData;
  }
}
```

---

## 7. Creating a New Feature — Step-by-Step

> Example: Adding a **`reminders`** feature.

### Step 1: Create the folder skeleton

```
features/reminders/
├── data/
│   ├── datasources/
│   │   └── reminder_local_datasource.dart
│   ├── models/
│   │   └── reminder_model.dart
│   └── repositories/
│       └── reminder_repository_impl.dart
├── domain/
│   ├── entities/
│   │   └── reminder_entity.dart
│   ├── repositories/
│   │   └── reminder_repository.dart
│   └── usecases/
│       ├── get_reminders_usecase.dart
│       ├── add_reminder_usecase.dart
│       ├── update_reminder_usecase.dart
│       └── delete_reminder_usecase.dart
└── presentation/
    ├── providers/
    │   └── reminder_provider.dart
    ├── screens/
    │   └── reminders_screen.dart
    └── widgets/
        └── reminder_card.dart
```

### Step 2: Build **domain first** (inside out)

1. Define `ReminderEntity` — pure Dart, no imports from packages.
2. Define `ReminderRepository` — abstract class with method signatures.
3. Write use cases — one class per operation.

### Step 3: Build **data layer**

1. Create `ReminderModel extends ReminderEntity` — add `fromJson`/`toJson`/`fromHive`/`toHive`.
2. Create `ReminderLocalDatasource` — Hive CRUD.
3. Create `ReminderRepositoryImpl implements ReminderRepository` — delegates to local datasource.

### Step 4: Build **presentation layer**

1. In `reminder_provider.dart` — wire datasource → repo → usecase → StateNotifier providers.
2. Create screens as `ConsumerStatefulWidget` or `ConsumerWidget`.
3. Extract repeating UI pieces into `widgets/`.

### Step 5: Register the route

Add `GoRoute` entry in `app_router.dart`.

### Step 6: Add constants

- New Hive box name → `storage_keys.dart`
- New asset files → `icon_assets.dart` or `image_assets.dart`
- New enums → `constants/enums/`

---

## 8. Naming Conventions

| Item | Convention | Example |
|------|-----------|---------|
| Feature folder | `snake_case`, singular noun | `auth/`, `home/`, `reminders/` |
| Entity | `*_entity.dart` | `reminder_entity.dart` |
| Model | `*_model.dart` | `reminder_model.dart` |
| Abstract repository | `*_repository.dart` | `reminder_repository.dart` |
| Repository impl | `*_repository_impl.dart` | `reminder_repository_impl.dart` |
| Local datasource | `*_local_datasource.dart` | `reminder_local_datasource.dart` |
| Remote datasource | `*_remote_datasource.dart` | `reminder_remote_datasource.dart` |
| Use case | `*_usecase.dart` | `get_reminders_usecase.dart` |
| Provider file | `*_provider.dart` | `reminder_provider.dart` |
| Screen | `*_screen.dart` | `reminders_screen.dart` |
| Widget | Descriptive `snake_case` | `reminder_card.dart` |
| Hive box names | `snake_case` string constant | `'reminders'` |
| Storage keys | `camelCase` string constant | `'lastSyncTimestamp'` |
| Dart classes | `PascalCase` | `ReminderEntity`, `GetRemindersUsecase` |

---

## 9. Nested Features (Sub-modules)

For large features like **ibadah** that contain multiple sub-features:

```
features/ibadah/
├── salah/
│   ├── data/ domain/ presentation/
├── fasting/
│   ├── data/ domain/ presentation/
├── dhikr/
│   ├── data/ domain/ presentation/
└── ibadah_shared/
    └── widgets/
        └── streak_calendar.dart     # Shared across salah, fasting, dhikr
```

### Rules for Nested Features

- Each sub-feature (`salah/`, `fasting/`) is a **complete** domain/data/presentation module.
- Shared code across sub-features goes into `*_shared/` (e.g., `ibadah_shared/`).
- Sub-features **can** import from `ibadah_shared/` and `core/`, but **never** from sibling sub-features.

---

## 10. Dependency Rules (Import Direction)

```
presentation  →  domain  ←  data
      │                       │
      └───────→ core ←────────┘
                  ↑
              constants
```

| From | Can Import |
|------|-----------|
| `presentation/` | `domain/`, `core/`, `constants/` |
| `data/` | `domain/`, `core/`, `constants/` |
| `domain/` | Only `constants/` (pure Dart) |
| `core/` | Only `constants/` and packages |
| `constants/` | Nothing from the project |

**Hard rule**: `domain/` never imports Flutter, Hive, Supabase, or any external package. It is pure Dart.
