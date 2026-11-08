# Dua Feature Module Documentation

The **Dua Module** in the **Amaal Tracker** application provides an offline-first, high-performance catalog of built-in authentic supplications, along with user-created custom duas, bookmarking, favoriting, and recitation streak tracking.

It is built following **Clean Architecture** principles (`presentation`, `domain`, `data`) and powered by **Riverpod** state management, **JSON asset data bundling**, and **Hive** local storage.

---

## Table of Contents
1. [Architectural Overview](#architectural-overview)
2. [Data Layer Architecture](#data-layer-architecture)
   - [Built-in Duas (Manifest-Driven JSON Assets)](#built-in-duas-manifest-driven-json-assets)
   - [User Data (Hive Boxes)](#user-data-hive-boxes)
   - [One-Time Migration from SQLite](#one-time-migration-from-sqlite)
3. [ID Strategy & Stability Contract](#id-strategy--stability-contract)
4. [How to Add New Built-in Duas Without Code Changes](#how-to-add-new-built-in-duas-without-code-changes)
5. [Directory & File Map](#directory--file-map)

---

## Architectural Overview

```
                          ┌──────────────────────────┐
                          │    UI / Screen Layer     │
                          │ (Categories, Dua List,   │
                          │  Dua Details, My Duas)   │
                          └─────────────┬────────────┘
                                        │
                                        ▼
                          ┌──────────────────────────┐
                          │    Riverpod Providers    │
                          │ (DuaNotifier, Detail,    │
                          │  CustomDuaFormNotifier)  │
                          └─────────────┬────────────┘
                                        │
                                        ▼
                          ┌──────────────────────────┐
                          │   DuaRepository (Domain) │
                          └─────────────┬────────────┘
                                        │
                                        ▼
                          ┌──────────────────────────┐
                          │    DuaRepositoryImpl     │
                          └──────┬────────────┬──────┘
                                 │            │
                                 ▼            ▼
                    ┌────────────────┐    ┌─────────────────┐
                    │ DuaAssetDS     │    │ DuaHiveDS       │
                    │ (JSON assets)  │    │ (Hive Storage)  │
                    └────────────────┘    └─────────────────┘
```

The domain layer is completely decoupled from storage implementation:
- **Entities**: `DuaEntity`, `CategoryEntity`, `CustomDuaEntity`
- **Datasources**:
  - `DuaAssetDatasource`: Loads, parses (off UI thread for large payloads), and caches built-in duas lazily.
  - `DuaHiveDatasource`: Persists custom duas, bookmarks, favorites, and recitations.
- **Repository**: `DuaRepositoryImpl` combines both datasources into unified entity streams.

---

## Data Layer Architecture

### Built-in Duas (Manifest-Driven JSON Assets)
All built-in duas are located under `assets/data/duas/`:
- `manifest.json`: Root registry with `schemaVersion`, `dataVersion`, `categoriesFile`, and list of `duaFiles`.
- `categories.json`: Category definitions (`id`, `name`, `iconKey`, `isPopular`, `sortOrder`).
- `duas_<category_slug>.json`: Category-specific dua lists.

Loading is **lazy per category**, with in-memory caching and on-demand search indexing. Corrupt or malformed entries are skipped gracefully without crashing the app.

### User Data (Hive Boxes)
Persisted using `DuaHiveRegistrar`:
1. `dua_custom_box` (`CustomDuaHiveModel`, TypeId: `80`)
2. `dua_recitations_box` (`DuaRecitationHiveModel`, TypeId: `81`)
3. `dua_bookmarks_box` (`Box<String>`)
4. `dua_favorites_box` (`Box<String>`)

### One-Time Migration from SQLite
On startup, `DuaHiveDatasource.checkAndMigrateFromSqlite()` detects if a legacy SQLite `dua.db` exists. If so, it migrates custom duas, bookmarks, favorites, and recitation logs to Hive, maps legacy IDs, and records a permanent migration flag in Hive so SQLite is never queried again.

---

## ID Strategy & Stability Contract
1. **Built-in Duas**: Use stable string identifiers (e.g. `dua_1`, `dua_2`, or category slug prefixes) that **never change** between versions.
2. **Custom Duas**: Prefixed with `custom_` (e.g. `custom_uuid`), ensuring no namespace collision with built-in IDs.
3. Bookmarks, favorites, and recitations are keyed on string IDs, ensuring user state survives JSON data updates.

---

## How to Add New Built-in Duas Without Code Changes

1. Create a new category JSON file, e.g. `assets/data/duas/duas_protection.json`, or add entries to an existing file.
2. If adding a new category, add an entry to `assets/data/duas/categories.json`.
3. Add the filename to `manifest.json` under `duaFiles`.
4. Bump `dataVersion` in `manifest.json`.
5. Run the app: the manifest loader discovers and renders the new entries immediately without any Dart changes!

---

## Directory & File Map

```
lib/features/dua/
├── data/
│   ├── datasources/
│   │   ├── dua_asset_datasource.dart     # Manifest-driven JSON asset loader & cache
│   │   └── dua_hive_datasource.dart      # Hive storage CRUD & SQLite migration
│   ├── models/
│   │   ├── category_model.dart           # Category JSON model
│   │   ├── custom_dua_hive_model.dart    # Hive TypeAdapter (TypeId: 80)
│   │   ├── custom_dua_model.dart         # Custom Dua data model
│   │   ├── dua_model.dart                # Built-in Dua JSON model
│   │   └── dua_recitation_hive_model.dart# Hive TypeAdapter (TypeId: 81)
│   ├── repositories/
│   │   └── dua_repository_impl.dart      # Unified Clean Architecture repository
│   ├── dua_hive_registrar.dart           # Hive adapter registration & box opener
│   └── DUA_DATA_SCHEMA.md                # JSON schema specification & contract
├── domain/
│   ├── entities/
│   │   ├── category_entity.dart          # Category domain entity
│   │   ├── custom_dua_entity.dart        # Custom Dua domain entity
│   │   └── dua_entity.dart               # Core Dua domain entity
│   └── repositories/
│       └── dua_repository.dart           # Repository interface contract
├── presentation/
│   ├── providers/
│   │   ├── custom_dua_form_provider.dart # Custom Dua creation & edit state
│   │   ├── dua_detail_provider.dart      # Family provider for Dua detail screen
│   │   └── dua_provider.dart             # Global Dua catalog & filter state
│   ├── screens/
│   │   ├── add_custom_dua_screen.dart    # Add/Edit custom dua screen
│   │   ├── dua_categories_screen.dart    # Categories grid & recently read
│   │   ├── dua_detail_screen.dart        # Dua reader, counter, actions & stats
│   │   ├── dua_list_screen.dart          # Filtered category dua list & search
│   │   └── my_duas_screen.dart           # Bookmarks, favorites, and custom duas
│   └── widgets/
│       ├── custom_dua_item.dart
│       ├── dua_category_card.dart
│       ├── dua_category_grid.dart
│       ├── dua_detail_actions.dart
│       ├── dua_detail_card.dart
│       ├── dua_filter_bar.dart
│       ├── dua_form_section.dart
│       ├── dua_header.dart
│       ├── dua_list_item.dart
│       ├── dua_navigation_row.dart
│       ├── dua_recitation_stats.dart
│       ├── dua_save_target_selector.dart
│       ├── dua_search_bar.dart
│       ├── dua_tab_bar.dart
│       ├── my_dua_item.dart
│       └── my_dua_list.dart
└── README.md
```
