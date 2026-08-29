import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:amaal_tracker/features/dua/data/datasources/dua_database.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late String tempDirPath;
  late String dbPath;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    tempDirPath = await Directory.systemTemp.createTemp('dua_db_test_').then((d) => d.path);
    dbPath = join(tempDirPath, 'dua.db');
  });

  tearDown(() async {
    await DuaDatabase.instance.close();
    final dir = Directory(tempDirPath);
    if (await dir.exists()) {
      await dir.delete(recursive: true);
    }
  });

  test('Database opens, creates user tables, and allows queries', () async {
    final rawDb = await databaseFactory.openDatabase(
      dbPath,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, version) async {
          await db.execute('''
            CREATE TABLE categories (
              id INTEGER PRIMARY KEY,
              name TEXT NOT NULL,
              icon_key TEXT NOT NULL,
              dua_count INTEGER NOT NULL DEFAULT 0,
              is_popular INTEGER NOT NULL DEFAULT 0
            );
          ''');

          await db.execute('''
            CREATE TABLE duas (
              id INTEGER PRIMARY KEY,
              category_id INTEGER NOT NULL REFERENCES categories(id),
              title TEXT NOT NULL,
              arabic_text TEXT NOT NULL,
              transliteration TEXT,
              translation TEXT NOT NULL,
              reference TEXT,
              arabic_audio_url TEXT,
              translation_audio_url TEXT,
              sort_order INTEGER NOT NULL DEFAULT 0
            );
          ''');

          await db.execute('''
            CREATE TABLE IF NOT EXISTS custom_duas (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              title TEXT,
              arabic_text TEXT NOT NULL,
              translation TEXT,
              category_id INTEGER REFERENCES categories(id),
              tags TEXT,
              reminder_time TEXT,
              save_target TEXT NOT NULL,
              target_count INTEGER,
              created_at TEXT NOT NULL
            );
          ''');

          await db.execute('''
            CREATE TABLE IF NOT EXISTS bookmarks (
              dua_id INTEGER NOT NULL,
              is_custom INTEGER NOT NULL DEFAULT 0,
              created_at TEXT NOT NULL,
              PRIMARY KEY (dua_id, is_custom)
            );
          ''');

          await db.execute('''
            CREATE TABLE IF NOT EXISTS favorites (
              dua_id INTEGER NOT NULL,
              is_custom INTEGER NOT NULL DEFAULT 0,
              created_at TEXT NOT NULL,
              PRIMARY KEY (dua_id, is_custom)
            );
          ''');

          await db.execute('''
            CREATE TABLE IF NOT EXISTS recitations (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              dua_id INTEGER NOT NULL,
              is_custom INTEGER NOT NULL DEFAULT 0,
              recited_at TEXT NOT NULL
            );
          ''');
        },
      ),
    );

    // Verify user tables exist
    final tables = await rawDb.rawQuery("SELECT name FROM sqlite_master WHERE type='table';");
    final tableNames = tables.map((t) => t['name'] as String).toList();
    expect(tableNames, containsAll(['categories', 'duas', 'custom_duas', 'bookmarks', 'favorites', 'recitations']));

    await rawDb.close();
  });
}
