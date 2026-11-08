import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:uuid/uuid.dart';

import '../../../../constants/storage/storage_keys.dart';
import '../models/custom_dua_hive_model.dart';
import '../models/custom_dua_model.dart';
import '../models/dua_recitation_hive_model.dart';

abstract class DuaHiveDatasource {
  Future<List<CustomDuaModel>> getCustomDuas();
  Future<String> createCustomDua(CustomDuaModel dua);
  Future<void> updateCustomDua(CustomDuaModel dua);
  Future<void> deleteCustomDua(String id);

  Future<Set<String>> getBookmarkedDuaIds();
  Future<Set<String>> getFavoriteDuaIds();
  Future<void> toggleBookmark(String duaId, {bool isCustom = false});
  Future<void> toggleFavorite(String duaId, {bool isCustom = false});

  Future<void> recordDuaRecitation(String duaId, {bool isCustom = false});
  Future<int> getRecitationStreak(String duaId, {bool isCustom = false});
  Future<DateTime?> getLastRecitedAt(String duaId, {bool isCustom = false});
  Future<List<String>> getRecentlyReadDuaIds({int limit = 3});

  Future<void> checkAndMigrateFromSqlite();
}

class DuaHiveDatasourceImpl implements DuaHiveDatasource {
  final _uuid = const Uuid();

  Box<CustomDuaHiveModel> get _customBox =>
      Hive.box<CustomDuaHiveModel>(StorageKeys.duaCustomBox);
  Box<String> get _bookmarksBox =>
      Hive.box<String>(StorageKeys.duaBookmarksBox);
  Box<String> get _favoritesBox =>
      Hive.box<String>(StorageKeys.duaFavoritesBox);
  Box<DuaRecitationHiveModel> get _recitationsBox =>
      Hive.box<DuaRecitationHiveModel>(StorageKeys.duaRecitationsBox);

  @override
  Future<List<CustomDuaModel>> getCustomDuas() async {
    final values = _customBox.values.toList();
    values.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return values.map((m) {
      final entity = m.toEntity();
      return CustomDuaModel(
        id: entity.id,
        title: entity.title,
        arabicText: entity.arabicText,
        transliteration: entity.transliteration,
        translation: entity.translation,
        reference: entity.reference,
        categoryId: entity.categoryId,
        tags: entity.tags,
        reminderTime: entity.reminderTime,
        saveTarget: entity.saveTarget,
        targetCount: entity.targetCount,
        createdAt: entity.createdAt,
        updatedAt: entity.updatedAt,
      );
    }).toList();
  }

  @override
  Future<String> createCustomDua(CustomDuaModel dua) async {
    final id = dua.id.isNotEmpty && dua.id != '0' ? dua.id : 'custom_${_uuid.v4()}';
    final model = CustomDuaHiveModel(
      id: id,
      title: dua.title,
      arabicText: dua.arabicText,
      transliteration: dua.transliteration,
      translation: dua.translation,
      reference: dua.reference,
      categoryId: dua.categoryId,
      tags: dua.tags,
      reminderTime: dua.reminderTime,
      saveTarget: dua.saveTarget.name,
      targetCount: dua.targetCount,
      createdAt: dua.createdAt,
      updatedAt: dua.updatedAt,
    );
    await _customBox.put(id, model);
    return id;
  }

  @override
  Future<void> updateCustomDua(CustomDuaModel dua) async {
    final model = CustomDuaHiveModel(
      id: dua.id,
      title: dua.title,
      arabicText: dua.arabicText,
      transliteration: dua.transliteration,
      translation: dua.translation,
      reference: dua.reference,
      categoryId: dua.categoryId,
      tags: dua.tags,
      reminderTime: dua.reminderTime,
      saveTarget: dua.saveTarget.name,
      targetCount: dua.targetCount,
      createdAt: dua.createdAt,
      updatedAt: DateTime.now(),
    );
    await _customBox.put(dua.id, model);
  }

  @override
  Future<void> deleteCustomDua(String id) async {
    await _customBox.delete(id);
    await _bookmarksBox.delete(id);
    await _favoritesBox.delete(id);

    // Remove recitations for this custom dua
    final keysToDelete = <dynamic>[];
    for (final entry in _recitationsBox.toMap().entries) {
      if (entry.value.duaId == id) {
        keysToDelete.add(entry.key);
      }
    }
    await _recitationsBox.deleteAll(keysToDelete);
  }

  @override
  Future<Set<String>> getBookmarkedDuaIds() async {
    return _bookmarksBox.values.toSet();
  }

  @override
  Future<Set<String>> getFavoriteDuaIds() async {
    return _favoritesBox.values.toSet();
  }

  @override
  Future<void> toggleBookmark(String duaId, {bool isCustom = false}) async {
    if (_bookmarksBox.containsKey(duaId)) {
      await _bookmarksBox.delete(duaId);
    } else {
      await _bookmarksBox.put(duaId, duaId);
    }
  }

  @override
  Future<void> toggleFavorite(String duaId, {bool isCustom = false}) async {
    if (_favoritesBox.containsKey(duaId)) {
      await _favoritesBox.delete(duaId);
    } else {
      await _favoritesBox.put(duaId, duaId);
    }
  }

  @override
  Future<void> recordDuaRecitation(String duaId, {bool isCustom = false}) async {
    final rec = DuaRecitationHiveModel(
      id: _uuid.v4(),
      duaId: duaId,
      isCustom: isCustom,
      recitedAt: DateTime.now(),
    );
    await _recitationsBox.add(rec);
  }

  @override
  Future<DateTime?> getLastRecitedAt(String duaId, {bool isCustom = false}) async {
    final matches = _recitationsBox.values
        .where((r) => r.duaId == duaId && r.isCustom == isCustom)
        .toList();
    if (matches.isEmpty) return null;
    matches.sort((a, b) => b.recitedAt.compareTo(a.recitedAt));
    return matches.first.recitedAt;
  }

  @override
  Future<int> getRecitationStreak(String duaId, {bool isCustom = false}) async {
    final matches = _recitationsBox.values
        .where((r) => r.duaId == duaId && r.isCustom == isCustom)
        .toList();
    if (matches.isEmpty) return 0;

    final uniqueDates = <DateTime>{};
    for (final rec in matches) {
      final dt = rec.recitedAt.toLocal();
      uniqueDates.add(DateTime(dt.year, dt.month, dt.day));
    }

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));

    DateTime current;
    if (uniqueDates.contains(today)) {
      current = today;
    } else if (uniqueDates.contains(yesterday)) {
      current = yesterday;
    } else {
      return 0;
    }

    int streak = 0;
    while (uniqueDates.contains(current)) {
      streak++;
      current = current.subtract(const Duration(days: 1));
    }

    return streak;
  }

  @override
  Future<List<String>> getRecentlyReadDuaIds({int limit = 3}) async {
    final list = _recitationsBox.values.toList();
    list.sort((a, b) => b.recitedAt.compareTo(a.recitedAt));
    final seen = <String>{};
    final result = <String>[];
    for (final rec in list) {
      if (seen.add(rec.duaId)) {
        result.add(rec.duaId);
        if (result.length >= limit) break;
      }
    }
    return result;
  }

  @override
  Future<void> checkAndMigrateFromSqlite() async {
    try {
      final docsDir = await getApplicationDocumentsDirectory();
      final dbPath = p.join(docsDir.path, 'dua.db');
      final dbFile = File(dbPath);
      if (!await dbFile.exists()) {
        return; // No old SQLite DB to migrate
      }

      // Check migration flag
      final flagBox = await Hive.openBox('migration_flags');
      final alreadyMigrated = flagBox.get(StorageKeys.duaSqliteMigratedKey, defaultValue: false) as bool;
      if (alreadyMigrated) {
        return;
      }

      final db = await sqflite.openDatabase(dbPath, readOnly: true);

      // 1. Migrate custom_duas
      try {
        final customRows = await db.query('custom_duas');
        for (final row in customRows) {
          final oldId = row['id'];
          final newId = 'custom_sqlite_$oldId';
          final model = CustomDuaHiveModel(
            id: newId,
            title: row['title'] as String? ?? 'Custom Dua',
            arabicText: row['arabic_text'] as String?,
            transliteration: row['transliteration'] as String?,
            translation: row['translation'] as String?,
            reference: row['reference'] as String?,
            categoryId: 'cat_${row['category_id'] ?? 1}',
            tags: (row['tags'] as String?)?.split(',').where((s) => s.isNotEmpty).toList() ?? const [],
            reminderTime: row['reminder_time'] as String?,
            saveTarget: row['save_target'] as String? ?? 'myDuas',
            targetCount: row['target_count'] as int?,
            createdAt: row['created_at'] != null
                ? DateTime.tryParse(row['created_at'] as String) ?? DateTime.now()
                : DateTime.now(),
          );
          await _customBox.put(newId, model);
        }
      } catch (e) {
        if (kDebugMode) debugPrint('Error migrating custom_duas: $e');
      }

      // 2. Migrate bookmarks
      try {
        final bookmarkRows = await db.query('bookmarks');
        for (final row in bookmarkRows) {
          final oldDuaId = row['dua_id'];
          final isCustom = (row['is_custom'] as int? ?? 0) == 1;
          final mappedId = isCustom ? 'custom_sqlite_$oldDuaId' : 'dua_$oldDuaId';
          await _bookmarksBox.put(mappedId, mappedId);
        }
      } catch (e) {
        if (kDebugMode) debugPrint('Error migrating bookmarks: $e');
      }

      // 3. Migrate favorites
      try {
        final favoriteRows = await db.query('favorites');
        for (final row in favoriteRows) {
          final oldDuaId = row['dua_id'];
          final isCustom = (row['is_custom'] as int? ?? 0) == 1;
          final mappedId = isCustom ? 'custom_sqlite_$oldDuaId' : 'dua_$oldDuaId';
          await _favoritesBox.put(mappedId, mappedId);
        }
      } catch (e) {
        if (kDebugMode) debugPrint('Error migrating favorites: $e');
      }

      // 4. Migrate recitations
      try {
        final recRows = await db.query('recitations');
        for (final row in recRows) {
          final oldDuaId = row['dua_id'];
          final isCustom = (row['is_custom'] as int? ?? 0) == 1;
          final mappedId = isCustom ? 'custom_sqlite_$oldDuaId' : 'dua_$oldDuaId';
          final recitedAt = row['recited_at'] != null
              ? DateTime.tryParse(row['recited_at'] as String) ?? DateTime.now()
              : DateTime.now();
          await _recitationsBox.add(
            DuaRecitationHiveModel(
              id: _uuid.v4(),
              duaId: mappedId,
              isCustom: isCustom,
              recitedAt: recitedAt,
            ),
          );
        }
      } catch (e) {
        if (kDebugMode) debugPrint('Error migrating recitations: $e');
      }

      await db.close();
      await flagBox.put(StorageKeys.duaSqliteMigratedKey, true);
      if (kDebugMode) debugPrint('Dua SQLite -> Hive migration successfully completed.');
    } catch (e) {
      if (kDebugMode) debugPrint('Dua migration error: $e');
    }
  }
}
