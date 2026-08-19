
# Amaal Tracker — Coding Practices Guide

> Zero dead code · Maximum reuse · Consistent imports · Offline-first

---

## 1. Asset Management

### 1.1 Directory Layout

```
assets/
├── data/                      # Static JSON datasets
│   └── dua_of_the_day.json
├── icons/                     # SVG icons and app icon PNGs
│   ├── app_icon.png
│   ├── app_icon_foreground.png
│   ├── female.svg
│   ├── google.svg
│   ├── logo.svg
│   ├── male.svg
│   └── no_bg_logo.svg
└── images/
    ├── backgrounds/           # Full-screen backgrounds
    │   ├── main-bg.webp
    │   ├── menstrual-bg.webp
    │   └── ramadan-bg.webp
    ├── auth-bg.webp
    └── splash-bg.webp

```

### 1.2 Registering Assets in `pubspec.yaml`

Every new asset **directory** must be registered:

```yaml
flutter:
  assets:
    - .env
    - assets/icons/
    - assets/images/
    - assets/images/backgrounds/
    - assets/data/

```

> **Rule**: Register the **directory**, not individual files. This auto-includes all files in that folder.

### 1.3 Constant Classes for Asset Paths

**Never write a raw asset path in a screen or widget.** Every asset has a constant in one of these files:

| Asset Type | Constant File | Class |
| --- | --- | --- |
| Icons (SVG/PNG) | `icon_assets.dart` | `IconAssets` |
| Images/Backgrounds | `image_assets.dart` | `ImageAssets` |

**How the classes are structured:**

```dart
// icon_assets.dart
abstract class IconAssets {
  static const String appIcon = 'assets/icons/app_icon.png';
  static const String logoSvg = 'assets/icons/logo.svg';
  static const String googleSvg = 'assets/icons/google.svg';
  static const String maleSvg = 'assets/icons/male.svg';
  static const String femaleSvg = 'assets/icons/female.svg';
}

```

```dart
// image_assets.dart
abstract class ImageAssets {
  static const String splashBg = 'assets/images/splash-bg.webp';
  static const String authBg = 'assets/images/auth-bg.webp';
  static const String mainBg = 'assets/images/backgrounds/main-bg.webp';
  static const String ramadanBg = 'assets/images/backgrounds/ramadan-bg.webp';
  static const String menstrualBg = 'assets/images/backgrounds/menstrual-bg.webp';
}

```

> **Note**: Classes use `abstract` to prevent instantiation — they are pure static containers.

### 1.4 Using Assets in Code

```dart
// ✅ CORRECT — always reference through constants
import 'package:amaal_tracker/constants/assets/icon_assets.dart';
import 'package:amaal_tracker/constants/assets/image_assets.dart';

SvgPicture.asset(IconAssets.googleSvg)
Image.asset(ImageAssets.splashBg, fit: BoxFit.cover)

```

```dart
// ❌ WRONG — never hardcode paths
SvgPicture.asset('assets/icons/google.svg')
Image.asset('assets/images/splash-bg.webp')

```

### 1.5 Adding a New Asset — Checklist

1. Drop the file into the correct `assets/` subfolder
2. If it's a **new directory**, add it to `pubspec.yaml` under `flutter.assets`
3. Add a `static const String` to `IconAssets` or `ImageAssets`
4. Import the constant class where you need it
5. **Never** reference the raw path string — always use the constant

---

## 2. Importing from `core/`

The `core/` folder holds feature-agnostic infrastructure. Import from it freely in any feature.

### 2.1 What Lives in `core/`

| Folder | Contents | Import When You Need |
| --- | --- | --- |
| `core/network/` | `ApiClient`, `ConnectivityService` | HTTP calls, checking online/offline status |
| `core/storage/` | `HiveStorageService`, `PreferenceService`, `TokenStorage` | Local data persistence, preferences, secure tokens |
| `core/sync/` | `SyncService`, `PendingSyncItem` | Offline queue management, background sync |
| `core/widgets/` | `AppButton`, `AppTextField`, `AuthBackButton`, `AuthEmailField`, `AuthPasswordField`, `AuthPrimaryButton`, `AuthInfoCard`, `SecurityInfoCard`, `SocialLoginButtons`, `ContactSupportFooter`, `CountdownTimerText`, `LanguageSelectorButton`, `PasswordStrengthIndicator`, `PasswordMatchIndicator`, `VerificationCodeField`, `UnverifiedAccountModal` | Any reusable UI component |

### 2.2 Import Style

Always use **package imports** (not relative `../` paths) for cross-layer imports:

```dart
// ✅ CORRECT — package imports for core
import 'package:amaal_tracker/core/widgets/app_button.dart';
import 'package:amaal_tracker/core/widgets/app_text_field.dart';
import 'package:amaal_tracker/core/network/api_client.dart';
import 'package:amaal_tracker/core/storage/hive_storage_service.dart';

```

Use **relative imports** only within the same feature's layer:

```dart
// ✅ CORRECT — relative import within the same feature
import '../providers/auth_state_provider.dart';  // inside auth/presentation/screens/
import '../../domain/entities/user_entity.dart';  // inside auth/data/models/

```

### 2.3 Widget Reuse Protocol

Before creating a new widget, **check these locations in order**:

1. **`core/widgets/`** — Does a generic version already exist?
2. **Your feature's `presentation/widgets/**` — Does a feature-specific version exist?
3. **Sibling feature's shared folder** (e.g., `ibadah_shared/widgets/`) — For sub-module shared widgets

**Promotion rule**: If a widget in `feature_a/presentation/widgets/` is now needed by `feature_b`, **move** it to `core/widgets/` and update all imports. Do not duplicate it.

---

## 3. Importing from `constants/`

### 3.1 What Lives in `constants/`

| Folder | File | Class | Contains |
| --- | --- | --- | --- |
| `constants/` | `app_constants.dart` | — | Barrel export of all constant files |
| `constants/app/` | `app_strings.dart` | `AppStrings` | Non-localized static text (app name, tagline) |
| `constants/assets/` | `icon_assets.dart` | `IconAssets` | Icon file paths |
| `constants/assets/` | `image_assets.dart` | `ImageAssets` | Image file paths |
| `constants/enums/` | `app_language.dart` | `AppLanguage` | Language enum with code, name, RTL flag |
| `constants/enums/` | `gender.dart` | `Gender` | Gender enum with string value |
| `constants/storage/` | `storage_keys.dart` | `StorageKeys` | All SharedPreferences/Hive/Secure key strings |

### 3.2 Barrel Export

`app_constants.dart` re-exports commonly used constants:

```dart
export 'assets/image_assets.dart';
export 'assets/icon_assets.dart';
export 'app/app_strings.dart';

```

You can import the barrel for convenience:

```dart
import 'package:amaal_tracker/constants/app_constants.dart';
// Now you have ImageAssets, IconAssets, AppStrings all at once

```

Or import specific files when you only need one thing:

```dart
import 'package:amaal_tracker/constants/enums/gender.dart';
import 'package:amaal_tracker/constants/storage/storage_keys.dart';

```

### 3.3 Adding New Constants

| What You're Adding | Where It Goes |
| --- | --- |
| A new SVG/PNG icon | `icon_assets.dart` → add a `static const String` |
| A new image/background | `image_assets.dart` → add a `static const String` |
| A new storage key | `storage_keys.dart` → add a `static const String` |
| A new enum type | `constants/enums/` → create a new file |
| A new static string | `app_strings.dart` → add a `static const String` |
| API endpoints | Create `constants/api/api_constants.dart` |
| Validation rules | Create `constants/validation/regex_constants.dart` |

---

## 4. Reusing Code Without Duplication

### 4.1 The Reuse Hierarchy

When implementing a feature, pull from existing code in this order:

```
1. constants/     →  Values, paths, keys, enums
2. core/widgets/  →  Generic UI components
3. core/network/  →  API client, connectivity
4. core/storage/  →  Hive, SharedPreferences, secure storage
5. core/sync/     →  Offline queue, sync logic
6. app/theme/     →  Colors, typography, spacing, theme
7. app/di/        →  Root-level providers
8. app/router/    →  Route names and navigation

```

### 4.2 Example: Building a New Screen

Here's what a typical screen imports — note how **everything** comes from shared code:

```dart
// From app/
import 'package:amaal_tracker/app/di/providers.dart';
import 'package:amaal_tracker/app/localization/app_strings_localized.dart';
import 'package:amaal_tracker/app/router/route_names.dart';
import 'package:amaal_tracker/app/theme/app_colors.dart';
import 'package:amaal_tracker/app/theme/app_typography.dart';

// From constants/
import 'package:amaal_tracker/constants/assets/icon_assets.dart';
import 'package:amaal_tracker/constants/assets/image_assets.dart';

// From core/widgets/
import 'package:amaal_tracker/core/widgets/app_button.dart';
import 'package:amaal_tracker/core/widgets/app_text_field.dart';
import 'package:amaal_tracker/core/widgets/auth_back_button.dart';

// From this feature's providers (relative import)
import '../providers/auth_state_provider.dart';

```

### 4.3 Pattern: Use Case Reuse

Each use case is a single-purpose class. **Never** put multiple operations in one use case.

```dart
// ✅ One class, one operation
class GetAmaalsUsecase {
  final HomeRepository repository;
  GetAmaalsUsecase(this.repository);

  Future<List<AmaalEntity>> call(DateTime date) {
    return repository.getAmaals(date);
  }
}

```

```dart
// ❌ WRONG — don't combine operations
class AmaalUsecase {
  Future<List<AmaalEntity>> getAll() { ... }
  Future<void> add() { ... }
  Future<void> delete() { ... }
}

```

### 4.4 Pattern: Provider Wiring

Follow this exact chain in every feature's `*_provider.dart`:

```dart
// Step 1: Datasource providers
final featureLocalDatasourceProvider = Provider((_) => FeatureLocalDatasource());
final featureRemoteDatasourceProvider = Provider((_) =>
    ApiFeatureRemoteDataSource()); // or MockFeatureRemoteDataSource()

// Step 2: Repository provider
final featureRepositoryProvider = Provider((ref) => FeatureRepositoryImpl(
      localDataSource: ref.read(featureLocalDatasourceProvider),
      remoteDataSource: ref.read(featureRemoteDatasourceProvider),
      connectivityService: ref.read(connectivityServiceProvider),
      syncService: ref.read(syncServiceProvider),
    ));

// Step 3: Use case providers
final getFeatureUsecaseProvider = Provider((ref) =>
    GetFeatureUsecase(ref.read(featureRepositoryProvider)));

// Step 4: State notifier provider
final featureStateProvider = StateNotifierProvider<FeatureNotifier, FeatureState>(
    (ref) => FeatureNotifier(
          getFeatureUsecase: ref.read(getFeatureUsecaseProvider),
          // ...
        ));

```

### 4.5 Pattern: State Classes

Every feature's state follows this structure:

```dart
abstract class FeatureState {
  const FeatureState();
}

class FeatureInitial extends FeatureState {
  const FeatureInitial();
}

class FeatureLoading extends FeatureState {
  const FeatureLoading();
}

class FeatureLoaded extends FeatureState {
  final List<FeatureEntity> items;
  const FeatureLoaded(this.items);
}

class FeatureError extends FeatureState {
  final String message;
  const FeatureError(this.message);
}

```

---

## 5. Zero Dead Code Policy

### 5.1 Rules

| Rule | Enforcement |
| --- | --- |
| **No unused imports** | Remove immediately. Run `dart fix --apply` regularly. |
| **No unused variables** | Every declared variable must be read. No `_unused` prefixes as a workaround. |
| **No unused parameters** | If a constructor parameter isn't used, remove it. |
| **No commented-out code** | Delete it. Git history preserves it if you need it later. |
| **No orphan files** | If a widget/screen/use case is no longer referenced, delete the file. |
| **No placeholder TODOs left in PRs** | Either implement or create a tracked issue. `// TODO:` must reference an action. |
| **No duplicate logic** | If the same 5+ lines appear twice, extract into a shared method/widget/utility. |

### 5.2 Before Every Commit

Run these checks:

```bash
# 1. Analyze for unused imports, dead code, lint issues
dart analyze

# 2. Auto-fix what can be auto-fixed
dart fix --apply

# 3. Check for unused files (manual — search for files with 0 importers)
grep -rL "import.*filename" lib/

```

### 5.3 Signs of Dead Code to Watch For

* A `_provider.dart` that is never `ref.watch()`ed or `ref.read()`
* An entity field that is never accessed in presentation or data
* A use case that exists but has no corresponding provider
* A widget file that no screen imports
* A constant that no file references
* An enum value that is never matched against

---

## 6. Model & Entity Practices

### 6.1 Entity Rules

* **Pure Dart only** — no Flutter imports, no package imports
* **All fields `final**` — immutability by default
* **`const` constructor** — for compile-time optimization
* **`copyWith` method** — for updating immutable objects
* **No serialization** — no `fromJson`, `toJson`, `fromHive`, `toHive`

```dart
class AmaalEntity {
  final String id;
  final String name;
  final String category;
  final bool isCompleted;
  final DateTime date;

  const AmaalEntity({
    required this.id,
    required this.name,
    required this.category,
    required this.isCompleted,
    required this.date,
  });

  AmaalEntity copyWith({ ... }) { ... }
}

```

### 6.2 Model Rules

* **Extends the entity** — inherits all fields, adds serialization
* Lives in `data/models/`
* **All serialization methods here** — `fromJson`, `toJson`, `fromHive`, `toHive`
* Handles snake_case ↔ camelCase conversion for API/Hive

```dart
class AmaalModel extends AmaalEntity {
  const AmaalModel({ required super.id, ... });

  factory AmaalModel.fromJson(Map<String, dynamic> json) { ... }
  Map<String, dynamic> toJson() { ... }
}

```

---

## 7. Theme & Styling Practices

### 7.1 Color Usage

**Always use `AppColors` constants.** Never write inline hex values in widgets.

```dart
// ✅ CORRECT
import 'package:amaal_tracker/app/theme/app_colors.dart';

Container(color: AppColors.primaryDark)
Text('Hello', style: TextStyle(color: AppColors.textPrimary))

```

```dart
// ❌ WRONG
Container(color: Color(0xFF02291B))

```

Available color groups in `AppColors`:

| Group | Examples |
| --- | --- |
| Primary | `primaryDark`, `primaryLight`, `primaryMedium` |
| Accent | `accentGold`, `textGold` |
| Text | `textPrimary`, `textSecondary`, `textMuted` |
| Status | `success`, `error`, `warning`, `info` |
| Surface | `surfaceLight`, `surfaceDark` |

### 7.2 Typography

Use `AppTypography` for text styles. Don't create ad-hoc `TextStyle` objects for standard text.

### 7.3 Spacing

Use `AppSpacing` constants for consistent padding/margins.

---

## 8. Localization Practices

### 8.1 Using Localized Strings

The app uses `LocalizedStrings` with Riverpod:

```dart
final currentLanguage = ref.watch(languageProvider);
final localized = LocalizedStrings.of(currentLanguage);

Text(localized.login)  // Returns translated string based on current language

```

### 8.2 Adding New Strings

1. Add the string property to `LocalizedStrings` base
2. Add translations for each supported language (en, ar, ur, hi)
3. Non-localized static strings go in `AppStrings`

---

## 9. Offline-First Coding Patterns

### 9.1 Repository Pattern for Offline-First

Every repository impl should:

1. **Always write to local first** via local datasource
2. **Check connectivity** before remote calls
3. **Enqueue to sync** if offline
4. **Cache remote response** locally on success

```dart
@override
Future<UserEntity> updateProfile({Gender? gender}) async {
  final isOnline = connectivityService.isOnline;

  if (isOnline) {
    try {
      final remoteUser = await remoteDataSource.completeProfile(gender: gender!.value);
      await localDataSource.saveUser(remoteUser);  // Cache remote response
      return remoteUser;
    } on NetworkException {
      // Fall through to offline handling
    }
  }

  // Offline path: save locally + enqueue sync
  final updatedUser = /* build model locally */;
  await localDataSource.saveUser(updatedUser);
  await syncService.enqueueAction(
    actionType: 'UPDATE_PROFILE',
    endpoint: '/user/profile',
    method: 'PATCH',
    payload: {'gender': gender?.value},
  );
  return updatedUser;
}

```

### 9.2 Sync Queue Pattern

Use `PendingSyncItem` to queue actions:

```dart
await syncService.enqueueAction(
  actionType: 'CREATE_AMAAL',   // Descriptive action name
  endpoint: '/amaals',           // API endpoint
  method: 'POST',                // HTTP method
  payload: amaalModel.toJson(),  // Serialized data
);

```

The `SyncService` automatically processes the queue when connectivity is restored.

---

## 10. Error Handling Practices

### 10.1 API Exceptions

The codebase uses typed exceptions from `ApiClient`:

| Exception | When |
| --- | --- |
| `ApiException` | Generic server error with message and status code |
| `NetworkException` | No internet / socket failure / timeout |
| `UnauthenticatedException` | 401 response — token expired |

### 10.2 Use Case Validation

Use cases validate input **before** calling the repository:

```dart
class LoginUseCase {
  Future<UserEntity> execute({required String email, required String password}) async {
    if (email.trim().isEmpty) {
      throw Exception('Email address is required.');
    }
    if (password.length < 6) {
      throw Exception('Password must be at least 6 characters.');
    }
    return await repository.login(email: email.trim(), password: password);
  }
}

```

### 10.3 StateNotifier Error Handling

Catch in the notifier, strip `Exception:` prefix, emit `AuthError`:

```dart
Future<bool> login({required String email, required String password}) async {
  state = const AuthLoading();
  try {
    final user = await _loginUseCase.execute(email: email, password: password);
    state = AuthAuthenticated(user);
    return true;
  } catch (e) {
    final errorMsg = e.toString().replaceAll('Exception: ', '');
    state = AuthError(errorMsg);
    return false;
  }
}

```

---

## 11. Quick Reference — Import Cheat Sheet

```dart
// ─── APP SHELL ─────────────────────────────────────────
import 'package:amaal_tracker/app/theme/app_colors.dart';
import 'package:amaal_tracker/app/theme/app_typography.dart';
import 'package:amaal_tracker/app/theme/app_spacing.dart';
import 'package:amaal_tracker/app/router/route_names.dart';
import 'package:amaal_tracker/app/di/providers.dart';
import 'package:amaal_tracker/app/localization/app_strings_localized.dart';

// ─── CONSTANTS ─────────────────────────────────────────
import 'package:amaal_tracker/constants/assets/icon_assets.dart';
import 'package:amaal_tracker/constants/assets/image_assets.dart';
import 'package:amaal_tracker/constants/enums/gender.dart';
import 'package:amaal_tracker/constants/enums/app_language.dart';
import 'package:amaal_tracker/constants/storage/storage_keys.dart';
import 'package:amaal_tracker/constants/app/app_strings.dart';

// ─── CORE WIDGETS ──────────────────────────────────────
import 'package:amaal_tracker/core/widgets/app_button.dart';
import 'package:amaal_tracker/core/widgets/app_text_field.dart';
import 'package:amaal_tracker/core/widgets/auth_back_button.dart';
import 'package:amaal_tracker/core/widgets/auth_email_field.dart';
import 'package:amaal_tracker/core/widgets/auth_password_field.dart';

