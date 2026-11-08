# Dua Data Schema Notes

## Overview
Built-in Duas are bundled as read-only JSON assets under `assets/data/duas/`. User-created custom duas, bookmarks, favorites, and recitation stats are persisted dynamically in local **Hive** boxes.

The asset loading system is **manifest-driven**: adding a new Dua category or file only requires creating the file under `assets/data/duas/` and listing it in `manifest.json`. No Dart code modifications are needed.

---

## 1. Asset Structure & Files

```
assets/data/duas/
├── manifest.json                  # Root registry and versioning
├── categories.json                # Core categories metadata
├── duas_morning_evening.json      # Duas for Morning & Evening
├── duas_daily_life.json           # Duas for Daily Life
└── duas_forgiveness.json          # Duas for Forgiveness
```

### `manifest.json`
- `schemaVersion` (int): Version of the JSON schema contract (current: `1`).
- `dataVersion` (int): Monotonically increasing data bundle revision.
- `categoriesFile` (string): Relative path to categories JSON file.
- `duaFiles` (List<string>): Array of relative paths to Dua collection files.

Example:
```json
{
  "schemaVersion": 1,
  "dataVersion": 1,
  "categoriesFile": "categories.json",
  "duaFiles": [
    "duas_morning_evening.json",
    "duas_daily_life.json",
    "duas_forgiveness.json"
  ]
}
```

---

## 2. Categories Schema (`categories.json`)
Array of category objects:

| Field | Type | Description |
|---|---|---|
| `id` | `string` | Unique category identifier (e.g. `cat_1`, `cat_morning`). |
| `name` | `string` | Human-readable category display title. |
| `iconKey` | `string` | Icon mapping key resolved by UI icon resolver. |
| `isPopular` | `boolean` | Flag indicating whether this category appears in the popular section. |
| `sortOrder` | `integer` | Category display order. |

Example:
```json
[
  {
    "id": "cat_1",
    "name": "Morning & Evening",
    "iconKey": "sun_moon",
    "isPopular": true,
    "sortOrder": 1
  }
]
```

---

## 3. Duas Schema (`duas_<category>.json`)
Array of Dua objects per file:

| Field | Type | Required | Description |
|---|---|---|---|
| `id` | `string` | Yes | Stable, unique ID (e.g. `dua_1`, `morning_001`). Never changed across versions. |
| `categoryId` | `string` | Yes | ID of category referencing `categories.json`. |
| `title` | `string` | Yes | Dua title / name. |
| `arabic` | `string` | Yes | Full Arabic text with diacritics/tashkeel (UTF-8 byte exact). |
| `transliteration` | `string?` | Optional | English phonetics/transliteration. |
| `translation` | `string` | Yes | English meaning or translation. |
| `reference` | `string?` | Optional | Hadith or Quranic citation (e.g. `Muslim 2721`). |
| `arabicAudioUrl` | `string?` | Optional | Audio recitation resource URL if available. |
| `translationAudioUrl` | `string?` | Optional | Audio translation resource URL if available. |
| `sortOrder` | `integer` | Yes | Ordering within category. |

Example:
```json
[
  {
    "id": "dua_3",
    "categoryId": "cat_1",
    "title": "Dua for Guidance & Piety",
    "arabic": "اللَّهُمَّ إِنِّي أَسْأَلُكَ الْهُدَى وَالتُّقَى وَالْعَفَافَ وَالْغِنَى",
    "transliteration": "Allahumma inni as-alukal-huda wat-tuqa wal-afafa wal-ghina",
    "translation": "O Allah, I ask You for guidance, piety, chastity, and self-sufficiency.",
    "reference": "Muslim 2721",
    "arabicAudioUrl": null,
    "translationAudioUrl": null,
    "sortOrder": 3
  }
]
```

---

## 4. ID Space & Stability Contract
1. **Built-in Duas**: Identifiers are prefixed strings (e.g. `dua_1`, `morning_001`). These IDs must remain constant across app versions to preserve user bookmarks, favorites, and recitation history.
2. **Custom Duas**: Always prefixed with `custom_` (e.g. `custom_c4a8f1...` or UUID), preventing any collision with built-in IDs.
3. **Legacy Migration**: Users upgrading from legacy SQLite releases (where built-in IDs were integer `1..5`) have their integer IDs migrated to `dua_1`..`dua_5` once during startup.

---

## 5. How to Add New Duas Without Code Changes
1. Create a new category JSON file, e.g. `assets/data/duas/duas_protection.json`, or append items to an existing category file.
2. If adding a new category, add its entry into `assets/data/duas/categories.json`.
3. Add the filename to `manifest.json` under `duaFiles`.
4. Bump `dataVersion` in `manifest.json`.
5. Run the app: the manifest loader discovers and loads the new duas automatically.
