import 'dart:io';
import 'package:flutter/services.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

class DuaDatabase {
  static final DuaDatabase instance = DuaDatabase._internal();
  static Database? _database;

  DuaDatabase._internal();

  factory DuaDatabase() => instance;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final docsDir = await getApplicationDocumentsDirectory();
    final dbPath = join(docsDir.path, 'dua.db');

    final dbFile = File(dbPath);
    if (!await dbFile.exists()) {
      final parentDir = dbFile.parent;
      if (!await parentDir.exists()) {
        await parentDir.create(recursive: true);
      }
      final data = await rootBundle.load('assets/db/dua.db');
      final bytes = data.buffer.asUint8List(
        data.offsetInBytes,
        data.lengthInBytes,
      );
      await dbFile.writeAsBytes(bytes, flush: true);
    }

    final db = await openDatabase(
      dbPath,
      version: 1,
      onCreate: (db, version) async {
        await _createTables(db);
      },
      onOpen: (db) async {
        await _createTables(db);
        try {
          await db.execute('ALTER TABLE custom_duas ADD COLUMN transliteration TEXT;');
          await db.execute('ALTER TABLE custom_duas ADD COLUMN reference TEXT;');
        } catch (_) {
          // Columns might already exist
        }
      },
    );

    return db;
  }

  Future<void> _createTables(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS custom_duas (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        arabic_text TEXT,
        transliteration TEXT,
        translation TEXT,
        reference TEXT,
        category_id INTEGER NOT NULL REFERENCES categories(id),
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
  }

  /// Close database connection (useful for testing and reset)
  Future<void> close() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }
}
