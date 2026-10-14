#!/usr/bin/env python3
"""
Convert Quran SQL dump to a normalized SQLite database (assets/db/quran.db).
Enriches ayahs with page, juz, hizb, and sajdah metadata using canonical Quran bounds,
and populates the surahs, juz, and meta tables.
"""

import os
import re
import sqlite3
import urllib.request
import json

SOURCE_SQL = "quran-simple.sql"
TARGET_DB = "assets/db/quran.db"

# Arabic diacritics regex
TASHKEEL_REGEX = re.compile(r'[\u0617-\u061A\u064B-\u0652\u0670\u06D6-\u06ED]')

def clean_arabic(text):
    return TASHKEEL_REGEX.sub('', text)

def main():
    os.makedirs(os.path.dirname(TARGET_DB), exist_ok=True)
    if os.path.exists(TARGET_DB):
        os.remove(TARGET_DB)

    print("Fetching Quran metadata from API...")
    req = urllib.request.urlopen("https://api.alquran.cloud/v1/meta")
    meta_json = json.loads(req.read().decode('utf-8'))['data']

    surahs_meta = meta_json['surahs']['references']
    juzs_meta = meta_json['juzs']['references']
    pages_meta = meta_json['pages']['references']
    hizbs_meta = meta_json['hizbQuarters']['references']
    sajdas_meta = meta_json['sajdas']['references']

    # Build lookup helpers for ayah navigation
    # Page lookup: list of (surah, ayah) start markers for each page (1 to 604)
    # Hizb quarter lookup: list of (surah, ayah) start markers
    # Juz lookup: list of (surah, ayah) start markers for each juz (1 to 30)

    # Let's map each (surah, ayah) to its juz, hizb, page, sajdah
    # Pre-parse sajda set: {(surah, ayah): is_sajdah}
    sajda_set = set()
    for s in sajdas_meta:
        sajda_set.add((s['surah'], s['ayah']))

    # To accurately map every ayah to page, hizb, and juz:
    # Notice pages_meta[p - 1] is the start of page p.
    # We can pre-calculate the page for each (surah, ayah)
    # Pages: 1..604
    page_starts = [(p_idx + 1, item['surah'], item['ayah']) for p_idx, item in enumerate(pages_meta)]
    juz_starts = [(j_idx + 1, item['surah'], item['ayah']) for j_idx, item in enumerate(juzs_meta)]
    hizb_starts = [(h_idx + 1, item['surah'], item['ayah']) for h_idx, item in enumerate(hizbs_meta)]

    conn = sqlite3.connect(TARGET_DB)
    cur = conn.cursor()

    cur.executescript("""
        PRAGMA page_size = 4096;
        PRAGMA synchronous = OFF;
        PRAGMA journal_mode = MEMORY;

        DROP TABLE IF EXISTS surahs;
        CREATE TABLE surahs (
            id INTEGER PRIMARY KEY,
            name_arabic TEXT NOT NULL,
            name_english TEXT NOT NULL,
            name_transliteration TEXT NOT NULL,
            revelation_type TEXT NOT NULL,
            ayah_count INTEGER NOT NULL,
            order_revealed INTEGER,
            start_page INTEGER NOT NULL
        );

        DROP TABLE IF EXISTS ayahs;
        CREATE TABLE ayahs (
            id INTEGER PRIMARY KEY,
            surah_id INTEGER NOT NULL,
            ayah_number INTEGER NOT NULL,
            text_arabic TEXT NOT NULL,
            text_clean TEXT NOT NULL,
            translation TEXT,
            transliteration TEXT,
            juz INTEGER NOT NULL,
            hizb INTEGER NOT NULL,
            page INTEGER NOT NULL,
            sajdah INTEGER NOT NULL DEFAULT 0,
            FOREIGN KEY (surah_id) REFERENCES surahs (id)
        );

        DROP TABLE IF EXISTS juz;
        CREATE TABLE juz (
            id INTEGER PRIMARY KEY,
            start_surah_id INTEGER NOT NULL,
            start_ayah_number INTEGER NOT NULL,
            end_surah_id INTEGER NOT NULL,
            end_ayah_number INTEGER NOT NULL,
            start_page INTEGER NOT NULL
        );

        DROP TABLE IF EXISTS meta;
        CREATE TABLE meta (
            key TEXT PRIMARY KEY,
            value TEXT NOT NULL
        );
    """)

    # Read and parse source SQL
    print("Parsing source SQL...")
    ayah_rows = []
    # Pattern to match: (1, 1, 1, 'text')
    # Notice values can span lines or have escaped quotes
    with open(SOURCE_SQL, 'r', encoding='utf-8') as f:
        content = f.read()

    # Extract all tuples: (\d+,\s*\d+,\s*\d+,\s*'((?:''|[^'])*)')
    pattern = re.compile(r"\(\s*(\d+)\s*,\s*(\d+)\s*,\s*(\d+)\s*,\s*'((?:''|[^'])*)'\s*\)")
    matches = pattern.findall(content)
    print(f"Extracted {len(matches)} ayahs from source SQL.")

    # Determine page, juz, hizb for each (surah, ayah)
    # We can walk monotonically because matches are sorted by surah, ayah
    current_page = 1
    current_juz = 1
    current_hizb = 1

    # Pointer indices
    page_ptr = 0 # points to next page start in page_starts
    juz_ptr = 0
    hizb_ptr = 0

    cur_transaction = conn
    with conn:
        for idx_str, sura_str, aya_str, text_str in matches:
            ayah_id = int(idx_str)
            s_num = int(sura_str)
            a_num = int(aya_str)
            text_arabic = text_str.replace("''", "'")
            clean_text = clean_arabic(text_arabic)

            # Advance page
            while page_ptr + 1 < len(page_starts):
                next_p, next_s, next_a = page_starts[page_ptr + 1]
                if (s_num > next_s) or (s_num == next_s and a_num >= next_a):
                    page_ptr += 1
                else:
                    break
            ayah_page = page_starts[page_ptr][0]

            # Advance juz
            while juz_ptr + 1 < len(juz_starts):
                next_j, next_s, next_a = juz_starts[juz_ptr + 1]
                if (s_num > next_s) or (s_num == next_s and a_num >= next_a):
                    juz_ptr += 1
                else:
                    break
            ayah_juz = juz_starts[juz_ptr][0]

            # Advance hizb (each hizb is 4 quarters, hizb = ceil(quarter / 4))
            while hizb_ptr + 1 < len(hizb_starts):
                next_h, next_s, next_a = hizb_starts[hizb_ptr + 1]
                if (s_num > next_s) or (s_num == next_s and a_num >= next_a):
                    hizb_ptr += 1
                else:
                    break
            # hizb_quarter is 1..240, hizb number is (hizb_quarter - 1) // 4 + 1 (1..60)
            quarter_idx = hizb_starts[hizb_ptr][0]
            ayah_hizb = (quarter_idx - 1) // 4 + 1

            is_sajdah = 1 if (s_num, a_num) in sajda_set else 0

            cur.execute("""
                INSERT INTO ayahs (id, surah_id, ayah_number, text_arabic, text_clean, translation, transliteration, juz, hizb, page, sajdah)
                VALUES (?, ?, ?, ?, ?, NULL, NULL, ?, ?, ?, ?)
            """, (ayah_id, s_num, a_num, text_arabic, clean_text, ayah_juz, ayah_hizb, ayah_page, is_sajdah))

        # Insert Surahs
        for s in surahs_meta:
            s_id = s['number']
            s_name_ar = s['name']
            s_name_en = s['englishNameTranslation']
            s_name_tr = s['englishName']
            s_rev = s['revelationType']
            s_count = s['numberOfAyahs']
            # Find start page for surah: page of ayah 1
            cur.execute("SELECT page FROM ayahs WHERE surah_id = ? AND ayah_number = 1", (s_id,))
            start_page = cur.fetchone()[0]

            cur.execute("""
                INSERT INTO surahs (id, name_arabic, name_english, name_transliteration, revelation_type, ayah_count, order_revealed, start_page)
                VALUES (?, ?, ?, ?, ?, ?, NULL, ?)
            """, (s_id, s_name_ar, s_name_en, s_name_tr, s_rev, s_count, start_page))

        # Insert Juz table
        for j_idx in range(len(juzs_meta)):
            j_id = j_idx + 1
            j_start = juzs_meta[j_idx]
            start_s = j_start['surah']
            start_a = j_start['ayah']

            # end of this juz is the ayah before next juz start, or end of Quran (114, 6)
            if j_idx + 1 < len(juzs_meta):
                next_start = juzs_meta[j_idx + 1]
                cur.execute("""
                    SELECT surah_id, ayah_number FROM ayahs
                    WHERE (surah_id < ?) OR (surah_id = ? AND ayah_number < ?)
                    ORDER BY id DESC LIMIT 1
                """, (next_start['surah'], next_start['surah'], next_start['ayah']))
                end_s, end_a = cur.fetchone()
            else:
                end_s, end_a = 114, 6

            cur.execute("SELECT page FROM ayahs WHERE surah_id = ? AND ayah_number = ?", (start_s, start_a))
            start_page = cur.fetchone()[0]

            cur.execute("""
                INSERT INTO juz (id, start_surah_id, start_ayah_number, end_surah_id, end_ayah_number, start_page)
                VALUES (?, ?, ?, ?, ?, ?)
            """, (j_id, start_s, start_a, end_s, end_a, start_page))

        # Meta table
        cur.execute("INSERT INTO meta (key, value) VALUES ('db_version', '1')")
        cur.execute("INSERT INTO meta (key, value) VALUES ('source', 'quran-simple.sql')")
        cur.execute("INSERT INTO meta (key, value) VALUES ('ayah_count', '6236')")

        # Indexes
        print("Creating indexes...")
        cur.execute("CREATE UNIQUE INDEX idx_ayahs_surah_ayah ON ayahs(surah_id, ayah_number);")
        cur.execute("CREATE INDEX idx_ayahs_juz ON ayahs(juz);")
        cur.execute("CREATE INDEX idx_ayahs_page ON ayahs(page);")
        cur.execute("CREATE INDEX idx_surahs_name_english ON surahs(name_english);")

    print("Vacuuming...")
    cur.execute("VACUUM;")
    conn.close()
    print("Database conversion completed successfully!")

if __name__ == '__main__':
    main()
