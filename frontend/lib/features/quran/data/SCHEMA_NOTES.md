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
