# Quran Database Schema Notes

## Source File Overview
- **File**: `quran-simple.sql` (1.4 MB, 6,605 lines)
- **Dialect**: MySQL dump (`CREATE DATABASE`, backticks, `ENGINE=MyISAM`, `auto_increment`, `DEFAULT CHARACTER SET utf8`).
- **Tables in source**: 1 table (`quran_text`) with 6,236 rows across 114 Surahs.
- **Source Columns**:
  - `` `index` `` (int(4), PK): sequential ayah index across the Quran (1..6236).
  - `` `sura` `` (int(3)): Surah number (1..114).
  - `` `aya` `` (int(3)): Ayah number within Surah (1..N).
  - `` `text` `` (text): Arabic Quranic text with diacritics.

## Source Data Mapping & Assumptions
- **Arabic Text (`text_arabic`)**: Mapped from `quran_text.text`.
- **Clean Arabic Text (`text_clean`)**: Computed by stripping Arabic diacritics/tashkeel (harakat, dagger alif, sukun, shaddah, etc.) for search.
- **Surahs Table**: Reconstructed from the 114 surah blocks, complemented with standard Quran metadata (Arabic name, English name, transliteration, revelation type, ayah count).
- **Metadata Enriched**:
  - `juz`, `hizb`, `page`, `sajdah`: Enriched using standard Quran navigation mappings (30 Juz, 604 Madani pages, 15 sajdas) derived from canonical Quran metadata.
  - `translation`, `transliteration`: Left `NULL` in the base database (source file is simple Arabic only; reserved for future translation packs / remote sync).
- **Target Normalized Tables**:
  - `surahs`: `id`, `name_arabic`, `name_english`, `name_transliteration`, `revelation_type`, `ayah_count`, `order_revealed`, `start_page`
  - `ayahs`: `id`, `surah_id`, `ayah_number`, `text_arabic`, `text_clean`, `translation`, `transliteration`, `juz`, `hizb`, `page`, `sajdah`
  - `juz`: `id`, `start_surah_id`, `start_ayah_number`, `end_surah_id`, `end_ayah_number`, `start_page`
  - `meta`: `key`, `value`

## Phase 5: Step 0 Bounded Data Audit Results
1. **Pages**: Exactly 604 distinct page values (`MIN(page) = 1`, `MAX(page) = 604`). Follows the canonical 604-page Madani Mushaf standard.
2. **Per-line layout data**: None. The `ayahs` table does not contain line numbers or per-word line coordinates. Per decision rule, Mushaf mode renders as justified, continuous RTL flowing text inside the decorative frame with banners at surah transitions. Mode labeled "Mushaf view" (not "13 Lines").
3. **Hizb, Ruku, Manzil**:
   - `hizb`: Present in `ayahs` (1..60).
   - `ruku`: Not present in database; omitted from headers/footers.
   - `manzil`: Not present in database; omitted from headers/footers.
4. **Arabic Fonts**:
   - No Arabic font was declared in `pubspec.yaml` (previously only `google_fonts` runtime dependency).
   - Added `AmiriQuran-Regular.ttf` (SIL Open Font License) to `assets/fonts/` and registered under `fonts:` in `pubspec.yaml`.
   - Updated `AppTypography.arabicBody` and added `AppTypography.arabicMushaf`.

