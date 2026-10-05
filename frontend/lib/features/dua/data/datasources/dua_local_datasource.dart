import '../models/category_model.dart';
import '../models/custom_dua_model.dart';
import '../models/dua_model.dart';
import 'dua_database.dart';

abstract class DuaLocalDatasource {
  Future<List<DuaModel>> getDuas();
  Future<List<DuaModel>> searchDuas(String query);
  Future<DuaModel?> getDuaById(int id);
  Future<List<CategoryModel>> getCategories();

  Future<List<DuaModel>> getBookmarkedDuas();
  Future<List<DuaModel>> getFavoriteDuas();
  Future<void> toggleBookmark(int duaId, {bool isCustom = false});
  Future<void> toggleFavorite(int duaId, {bool isCustom = false});

  Future<List<CustomDuaModel>> getCustomDuas();
  Future<int> createCustomDua(CustomDuaModel dua);
  Future<void> updateCustomDua(CustomDuaModel dua);
  Future<void> deleteCustomDua(int id);

  Future<void> recordDuaRecitation(int duaId, {bool isCustom = false});
  Future<int> getRecitationStreak(int duaId, {bool isCustom = false});
  Future<DateTime?> getLastRecitedAt(int duaId, {bool isCustom = false});
  Future<List<DuaModel>> getRecentlyRead({int limit = 3});
}

class DuaLocalDatasourceImpl implements DuaLocalDatasource {
  final DuaDatabase _duaDatabase;

  DuaLocalDatasourceImpl(this._duaDatabase);

  @override
  Future<List<DuaModel>> getDuas() async {
    final db = await _duaDatabase.database;
    final maps = await db.query('duas', orderBy: 'sort_order ASC, id ASC');
    return maps.map((map) => DuaModel.fromMap(map)).toList();
  }

  @override
  Future<List<DuaModel>> searchDuas(String query) async {
    final db = await _duaDatabase.database;
    final q = '%$query%';
    final maps = await db.query(
      'duas',
      where: 'title LIKE ? OR arabic_text LIKE ? OR translation LIKE ?',
      whereArgs: [q, q, q],
      orderBy: 'sort_order ASC, id ASC',
    );
    return maps.map((map) => DuaModel.fromMap(map)).toList();
  }

  @override
  Future<DuaModel?> getDuaById(int id) async {
    final db = await _duaDatabase.database;
    final maps = await db.query(
      'duas',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return DuaModel.fromMap(maps.first);
  }

  @override
  Future<List<CategoryModel>> getCategories() async {
    final db = await _duaDatabase.database;
    final maps = await db.query('categories', orderBy: 'id ASC');
    return maps.map((map) => CategoryModel.fromMap(map)).toList();
  }

  @override
  Future<List<DuaModel>> getBookmarkedDuas() async {
    final db = await _duaDatabase.database;
    final maps = await db.rawQuery('''
      SELECT d.* FROM duas d
      INNER JOIN bookmarks b ON d.id = b.dua_id
      WHERE b.is_custom = 0
      ORDER BY b.created_at DESC
    ''');
    return maps.map((map) => DuaModel.fromMap(map)).toList();
  }

  @override
  Future<List<DuaModel>> getFavoriteDuas() async {
    final db = await _duaDatabase.database;
    final maps = await db.rawQuery('''
      SELECT d.* FROM duas d
      INNER JOIN favorites f ON d.id = f.dua_id
      WHERE f.is_custom = 0
      ORDER BY f.created_at DESC
    ''');
    return maps.map((map) => DuaModel.fromMap(map)).toList();
  }

  @override
  Future<void> toggleBookmark(int duaId, {bool isCustom = false}) async {
    final db = await _duaDatabase.database;
    final isCustomVal = isCustom ? 1 : 0;
    final countRes = await db.query(
      'bookmarks',
      where: 'dua_id = ? AND is_custom = ?',
      whereArgs: [duaId, isCustomVal],
    );
    if (countRes.isNotEmpty) {
      await db.delete(
        'bookmarks',
        where: 'dua_id = ? AND is_custom = ?',
        whereArgs: [duaId, isCustomVal],
      );
    } else {
      await db.insert('bookmarks', {
        'dua_id': duaId,
        'is_custom': isCustomVal,
        'created_at': DateTime.now().toIso8601String(),
      });
    }
  }

  @override
  Future<void> toggleFavorite(int duaId, {bool isCustom = false}) async {
    final db = await _duaDatabase.database;
    final isCustomVal = isCustom ? 1 : 0;
    final countRes = await db.query(
      'favorites',
      where: 'dua_id = ? AND is_custom = ?',
      whereArgs: [duaId, isCustomVal],
    );
    if (countRes.isNotEmpty) {
      await db.delete(
        'favorites',
        where: 'dua_id = ? AND is_custom = ?',
        whereArgs: [duaId, isCustomVal],
      );
    } else {
      await db.insert('favorites', {
        'dua_id': duaId,
        'is_custom': isCustomVal,
        'created_at': DateTime.now().toIso8601String(),
      });
    }
  }

  @override
  Future<List<CustomDuaModel>> getCustomDuas() async {
    final db = await _duaDatabase.database;
    final maps = await db.query('custom_duas', orderBy: 'created_at DESC');
    return maps.map((map) => CustomDuaModel.fromMap(map)).toList();
  }

  @override
  Future<int> createCustomDua(CustomDuaModel dua) async {
    final db = await _duaDatabase.database;
    final map = dua.toMap();
    map.remove('id');
    final id = await db.insert('custom_duas', map);
    return id;
  }

  @override
  Future<void> updateCustomDua(CustomDuaModel dua) async {
    final db = await _duaDatabase.database;
    await db.update(
      'custom_duas',
      dua.toMap(),
      where: 'id = ?',
      whereArgs: [dua.id],
    );
  }

  @override
  Future<void> deleteCustomDua(int id) async {
    final db = await _duaDatabase.database;
    await db.delete('custom_duas', where: 'id = ?', whereArgs: [id]);
    await db.delete(
      'bookmarks',
      where: 'dua_id = ? AND is_custom = 1',
      whereArgs: [id],
    );
    await db.delete(
      'favorites',
      where: 'dua_id = ? AND is_custom = 1',
      whereArgs: [id],
    );
    await db.delete(
      'recitations',
      where: 'dua_id = ? AND is_custom = 1',
      whereArgs: [id],
    );
  }

  @override
  Future<void> recordDuaRecitation(int duaId, {bool isCustom = false}) async {
    final db = await _duaDatabase.database;
    await db.insert('recitations', {
      'dua_id': duaId,
      'is_custom': isCustom ? 1 : 0,
      'recited_at': DateTime.now().toIso8601String(),
    });
  }

  @override
  Future<DateTime?> getLastRecitedAt(int duaId, {bool isCustom = false}) async {
    final db = await _duaDatabase.database;
    final maps = await db.query(
      'recitations',
      columns: ['recited_at'],
      where: 'dua_id = ? AND is_custom = ?',
      whereArgs: [duaId, isCustom ? 1 : 0],
      orderBy: 'recited_at DESC',
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return DateTime.parse(maps.first['recited_at'] as String);
  }

  @override
  Future<int> getRecitationStreak(int duaId, {bool isCustom = false}) async {
    final db = await _duaDatabase.database;
    final maps = await db.query(
      'recitations',
      columns: ['recited_at'],
      where: 'dua_id = ? AND is_custom = ?',
      whereArgs: [duaId, isCustom ? 1 : 0],
      orderBy: 'recited_at DESC',
    );
    if (maps.isEmpty) return 0;

    final uniqueDates = <DateTime>{};
    for (final map in maps) {
      final dt = DateTime.parse(map['recited_at'] as String).toLocal();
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
  Future<List<DuaModel>> getRecentlyRead({int limit = 3}) async {
    final db = await _duaDatabase.database;
    final maps = await db.rawQuery('''
      SELECT d.*, MAX(r.recited_at) as max_recited FROM duas d
      INNER JOIN recitations r ON d.id = r.dua_id
      WHERE r.is_custom = 0
      GROUP BY d.id
      ORDER BY max_recited DESC
      LIMIT ?
    ''', [limit]);
    return maps.map((map) => DuaModel.fromMap(map)).toList();
  }
}
