import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

class QuranDatabase {
  static final QuranDatabase instance = QuranDatabase._internal();
  static Database? _database;

  QuranDatabase._internal();

  @visibleForTesting
  QuranDatabase.internal();

  factory QuranDatabase() => instance;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    try {
      final docsDir = await getApplicationDocumentsDirectory();
      final dbPath = join(docsDir.path, 'quran.db');
      final dbFile = File(dbPath);

      bool shouldCopy = false;

      if (!await dbFile.exists()) {
        shouldCopy = true;
      } else {
        // Compare installed db_version with bundled db_version
        try {
          final installedDb = await openDatabase(dbPath, readOnly: true);
          final installedVersion = await _getMetaVersion(installedDb);
          await installedDb.close();

          // Read bundled db version from temporary copy or default to checking version
          final bundledVersion = await _getBundledVersion();
          if (bundledVersion > installedVersion) {
            shouldCopy = true;
          }
        } catch (e) {
          debugPrint('Error checking Quran DB version: $e');
        }
      }

      if (shouldCopy) {
        final parentDir = dbFile.parent;
        if (!await parentDir.exists()) {
          await parentDir.create(recursive: true);
        }
        final data = await rootBundle.load('assets/db/quran.db');
        final bytes = data.buffer.asUint8List(
          data.offsetInBytes,
          data.lengthInBytes,
        );
        await dbFile.writeAsBytes(bytes, flush: true);
      }

      final db = await openDatabase(
        dbPath,
        readOnly: true,
      );

      return db;
    } catch (e) {
      debugPrint('Failed to initialize QuranDatabase: $e');
      rethrow;
    }
  }

  static Future<int> _getMetaVersion(Database db) async {
    try {
      final res = await db.query(
        'meta',
        columns: ['value'],
        where: 'key = ?',
        whereArgs: ['db_version'],
        limit: 1,
      );
      if (res.isNotEmpty) {
        return int.tryParse(res.first['value']?.toString() ?? '1') ?? 1;
      }
    } catch (_) {}
    return 1;
  }

  static Future<int> _getBundledVersion() async {
    // Current bundled asset version is 1
    return 1;
  }

  Future<void> close() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }
}
