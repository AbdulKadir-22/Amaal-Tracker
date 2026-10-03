# Zikr (Dhikr) Feature Module Documentation

The **Zikr (Dhikr & Tasbeeh) Module** in the **Amaal Tracker** application provides an offline-first, feature-rich digital Tasbeeh counter, daily Dhikr progress tracking, custom Dhikr management, history logging, and reminder management.

It is built following **Clean Architecture** principles (`presentation`, `domain`, `data`) and powered by **Riverpod** state management and **Hive** local storage.

---

## Table of Contents
1. [Architectural Overview](#architectural-overview)
2. [End-to-End Feature Workflows](#end-to-end-feature-workflows)
   - [1. Dhikr Overview & Analytics Dashboard](#1-dhikr-overview--analytics-dashboard)
   - [2. Interactive Digital Tasbeeh Counter](#2-interactive-digital-tasbeeh-counter)
   - [3. Custom Dhikr Management](#3-custom-dhikr-management)
   - [4. Dhikr History & Activity Log](#4-dhikr-history--activity-log)
   - [5. Dhikr Reminders & Notifications](#5-dhikr-reminders--notifications)
3. [Offline-First & Hive Storage Schema](#offline-first--hive-storage-schema)
4. [State Management Breakdown](#state-management-breakdown)
5. [Directory & File Map](#directory--file-map)

---

## Architectural Overview

```
                          ┌──────────────────────────┐
                          │    UI / Screen Layer     │
                          │ (Overview, Counter,      │
                          │  My Zikr, History...)    │
                          └─────────────┬────────────┘
                                        │
                                        ▼
                          ┌──────────────────────────┐
                          │    Riverpod Providers    │
                          │ (ZikrNotifier, History,  │
                          │  Reminders Notifier)     │
                          └─────────────┬────────────┘
                                        │
                                        ▼
                          ┌──────────────────────────┐
                          │   ZikrRepository (Data)  │
                          └─────────────┬────────────┘
                                        │
                                        ▼
                          ┌──────────────────────────┐
                          │  ZikrLocalDatasourceImpl │
                          │     (Hive Database)      │
                          └──────────────────────────┘
```

The module isolates domain entities from database models and UI representations:
- **Entities**: `ZikrEntity`, `ZikrHistoryEntity`, `ZikrReminderEntity`
- **Models**: `ZikrModel`, `ZikrHistoryModel`, `ZikrReminderModel` (Hive TypeAdapters)
- **Providers**: `zikrStateNotifierProvider`, `zikrHistoryStateNotifierProvider`, `zikrReminderStateNotifierProvider`

---

## End-to-End Feature Workflows

### 1. Dhikr Overview & Analytics Dashboard
- **Screen**: `ZikrOverviewScreen` (`/zikr`)
- **Key Features**:
  - Displays **Daily Goal Progress** ring indicator (e.g., today total vs 1,000 daily goal).
  - Displays analytics metrics: **Current Day Total**, **Streak Days**, and **All-Time Total Dhikr**.
  - Renders **Quick Dhikr Grid** for quick counter access to popular Adhkar (SubhanAllah, Alhamdulillah, Allahu Akbar, La ilaha illallah).
  - Renders **Custom Dhikr List** with progress bars.

---

### 2. Interactive Digital Tasbeeh Counter
- **Screen**: `ZikrCounterScreen` (`/zikr/counter`)
- **Key Features**:
  - Interactive full-screen tactile counter ring.
  - **Haptic Feedback**: Fires `HapticFeedback.lightImpact()` on each count increment.
  - **Pulse Animation**: Animated scale pulse feedback on tap.
  - **Counter Controls**:
    - Tap anywhere on ring to increment count by +1.
    - **Undo Button**: Decrements count and removes the corresponding history log entry.
    - **Reset Button**: Resets current count back to 0.
    - **Set Count Modal**: Direct manual count entry.
    - **Edit Target Modal**: Modify goal target count on the fly.
  - Automatically records timestamped entries into Hive `ZikrHistoryBox` on count increments.

---

### 3. Custom Dhikr Management
- **Screen/Sheet**: `MyZikrScreen` (`/zikr/my-zikr`) & `AddZikrSheet`
- **Key Features**:
  - Distinguishes **Default Adhkar** from **Custom Adhkar**.
  - Modal bottom sheet to create custom Dhikr entries:
    - Title, Arabic text, Translation, Target Count, Optional Reminder Time & Days.
  - Swipe/button options to edit target count or delete custom Dhikr entries.

---

### 4. Dhikr History & Activity Log
- **Screen**: `ZikrHistoryScreen` (`/zikr/history`)
- **Key Features**:
  - Grouped timeline history view (Today, Yesterday, Older).
  - Listens to `ZikrNotifier` state changes to keep history automatically updated.
  - Displays timestamp, title, Arabic text, count added, and target completion ratio.

---

### 5. Dhikr Reminders & Notifications
- **Screen**: `ZikrRemindersScreen` (`/zikr/reminders`)
- **Key Features**:
  - Pre-seeded reminders (Morning Dhikr 07:00 AM, Evening Dhikr 06:30 PM, After Fajr, Before Sleep, Protection Dhikr).
  - Toggle switch to enable/disable specific reminders.
  - Custom reminder time selector and repeat days picker.

---

## Offline-First & Hive Storage Schema

The module operates 100% offline using three dedicated Hive boxes:

1. **`zikrBox` (`ZikrModel`)**:
   - Stores all active default and user-created custom Dhikr entries.
   - Fields: `id`, `title`, `arabic`, `translation`, `targetCount`, `currentCount`, `reminderTime`, `repeatDays`, `reminderLabel`, `createdAt`, `isCustom`.

2. **`zikrHistoryBox` (`ZikrHistoryModel`)**:
   - Stores timestamped log entries for every counter increment/session.
   - Fields: `id`, `zikrId`, `title`, `arabic`, `count`, `targetCount`, `timestamp`, `date`.

3. **`zikrReminderBox` (`ZikrReminderModel`)**:
   - Stores schedule settings for Dhikr notifications.
   - Fields: `id`, `zikrId`, `title`, `description`, `time`, `repeatDays`, `label`, `enabled`, `iconName`.

Auto-seeding logic initializes default Adhkar and initial history on first app launch if boxes are empty.

---

## State Management Breakdown

All providers are declared in [`lib/app/di/providers.dart`](file:///home/ariont/Code/Freelance/Amaal-Tracker/frontend/lib/app/di/providers.dart):

```dart
final zikrLocalDatasourceProvider = Provider<ZikrLocalDatasource>(...);
final zikrRepositoryProvider = Provider<ZikrRepository>(...);

final zikrStateNotifierProvider = StateNotifierProvider<ZikrNotifier, ZikrState>(...);
final zikrHistoryStateNotifierProvider = StateNotifierProvider<ZikrHistoryNotifier, ZikrHistoryState>(...);
final zikrReminderStateNotifierProvider = StateNotifierProvider<ZikrReminderNotifier, ZikrReminderState>(...);
```

---

## Directory & File Map

```
lib/features/zikr/
├── data/
│   ├── datasources/
│   │   └── zikr_local_datasource.dart     # Hive CRUD operations & auto-seeding
│   ├── models/
│   │   ├── zikr_history_model.dart        # Hive TypeAdapter (TypeId: 2)
│   │   ├── zikr_model.dart                # Hive TypeAdapter (TypeId: 1)
│   │   └── zikr_reminder_model.dart       # Hive TypeAdapter (TypeId: 3)
│   ├── repositories/
│   │   └── zikr_repository_impl.dart      # Maps models to domain entities
│   └── zikr_hive_registrar.dart           # Adapter registration helper
├── domain/
│   ├── entities/
│   │   ├── zikr_entity.dart               # Core Dhikr entity & progress logic
│   │   ├── zikr_history_entity.dart       # History log entity
│   │   └── zikr_reminder_entity.dart      # Reminder entity
│   └── repositories/
│       └── zikr_repository.dart           # Repository interface contract
└── presentation/
    ├── providers/
    │   ├── zikr_history_provider.dart     # History state notifier
    │   ├── zikr_provider.dart             # Main Dhikr counter state notifier
    │   └── zikr_reminder_provider.dart    # Reminder state notifier
    ├── screens/
    │   ├── my_zikr_screen.dart            # Custom & Default Dhikr list management
    │   ├── zikr_counter_screen.dart       # Interactive Tasbeeh counter screen
    │   ├── zikr_history_screen.dart       # Activity log timeline screen
    │   ├── zikr_overview_screen.dart      # Analytics & dashboard screen
    │   ├── zikr_placeholder_screen.dart   # Route placeholder
    │   └── zikr_reminders_screen.dart     # Dhikr reminder settings screen
    └── widgets/
        ├── add_zikr_sheet.dart            # Bottom sheet for creating custom Dhikr
        ├── custom_zikr_list.dart          # Reusable custom Dhikr list widget
        ├── quick_zikr_grid.dart           # Quick selection Dhikr grid widget
        └── zikr_overview_card.dart        # Dashboard daily progress card
```
