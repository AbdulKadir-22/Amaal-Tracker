import '../../domain/entities/category_entity.dart';
import '../../domain/entities/custom_dua_entity.dart';
import '../../domain/entities/dua_entity.dart';
import '../../domain/repositories/dua_repository.dart';
import '../datasources/dua_asset_datasource.dart';
import '../datasources/dua_hive_datasource.dart';
import '../models/custom_dua_model.dart';

class DuaRepositoryImpl implements DuaRepository {
  final DuaAssetDatasource _assetDatasource;
  final DuaHiveDatasource _hiveDatasource;

  DuaRepositoryImpl({
    required DuaAssetDatasource assetDatasource,
    required DuaHiveDatasource hiveDatasource,
  })  : _assetDatasource = assetDatasource,
        _hiveDatasource = hiveDatasource;

  @override
  Future<List<DuaEntity>> getDuas() async {
    return _assetDatasource.getAllDuas();
  }

  @override
  Future<List<DuaEntity>> searchDuas(String query) async {
    final builtIn = await _assetDatasource.searchDuas(query);
    final custom = await _hiveDatasource.getCustomDuas();
    final q = query.trim().toLowerCase();
    final matchingCustom = custom.where((c) {
      return c.title.toLowerCase().contains(q) ||
          (c.translation != null && c.translation!.toLowerCase().contains(q)) ||
          (c.transliteration != null && c.transliteration!.toLowerCase().contains(q)) ||
          (c.arabicText != null && c.arabicText!.contains(q)) ||
          (c.reference != null && c.reference!.toLowerCase().contains(q));
    }).map((c) => c.toDuaEntity());

    return [...builtIn, ...matchingCustom];
  }

  @override
  Future<DuaEntity?> getDuaById(String id) async {
    // Check built-in first
    final builtIn = await _assetDatasource.getDuaById(id);
    if (builtIn != null) return builtIn;

    // Check custom
    final custom = await _hiveDatasource.getCustomDuas();
    for (final c in custom) {
      if (c.id == id) return c.toDuaEntity();
    }
    return null;
  }

  @override
  Future<List<CategoryEntity>> getCategories() async {
    return _assetDatasource.getCategories();
  }

  @override
  Future<List<DuaEntity>> getBookmarkedDuas() async {
    final bookmarkedIds = await _hiveDatasource.getBookmarkedDuaIds();
    if (bookmarkedIds.isEmpty) return [];

    final allBuiltIn = await _assetDatasource.getAllDuas();
    final allCustom = await _hiveDatasource.getCustomDuas();

    final result = <DuaEntity>[];
    for (final id in bookmarkedIds) {
      final builtInMatch = allBuiltIn.where((d) => d.id == id).firstOrNull;
      if (builtInMatch != null) {
        result.add(builtInMatch);
        continue;
      }
      final customMatch = allCustom.where((c) => c.id == id).firstOrNull;
      if (customMatch != null) {
        result.add(customMatch.toDuaEntity());
      }
    }
    return result;
  }

  @override
  Future<List<DuaEntity>> getFavoriteDuas() async {
    final favoriteIds = await _hiveDatasource.getFavoriteDuaIds();
    if (favoriteIds.isEmpty) return [];

    final allBuiltIn = await _assetDatasource.getAllDuas();
    final allCustom = await _hiveDatasource.getCustomDuas();

    final result = <DuaEntity>[];
    for (final id in favoriteIds) {
      final builtInMatch = allBuiltIn.where((d) => d.id == id).firstOrNull;
      if (builtInMatch != null) {
        result.add(builtInMatch);
        continue;
      }
      final customMatch = allCustom.where((c) => c.id == id).firstOrNull;
      if (customMatch != null) {
        result.add(customMatch.toDuaEntity());
      }
    }
    return result;
  }

  @override
  Future<void> toggleBookmark(String duaId, {bool isCustom = false}) async {
    await _hiveDatasource.toggleBookmark(duaId, isCustom: isCustom);
  }

  @override
  Future<void> toggleFavorite(String duaId, {bool isCustom = false}) async {
    await _hiveDatasource.toggleFavorite(duaId, isCustom: isCustom);
  }

  @override
  Future<List<CustomDuaEntity>> getCustomDuas() async {
    return _hiveDatasource.getCustomDuas();
  }

  @override
  Future<String> createCustomDua(CustomDuaEntity dua) async {
    final model = CustomDuaModel(
      id: dua.id,
      title: dua.title,
      arabicText: dua.arabicText,
      transliteration: dua.transliteration,
      translation: dua.translation,
      reference: dua.reference,
      categoryId: dua.categoryId,
      tags: dua.tags,
      reminderTime: dua.reminderTime,
      saveTarget: dua.saveTarget,
      targetCount: dua.targetCount,
      createdAt: dua.createdAt,
      updatedAt: dua.updatedAt,
    );
    final id = await _hiveDatasource.createCustomDua(model);
    if (dua.saveTarget == SaveTarget.bookmarks) {
      await _hiveDatasource.toggleBookmark(id, isCustom: true);
    }
    return id;
  }

  @override
  Future<void> updateCustomDua(CustomDuaEntity dua) async {
    final model = CustomDuaModel(
      id: dua.id,
      title: dua.title,
      arabicText: dua.arabicText,
      transliteration: dua.transliteration,
      translation: dua.translation,
      reference: dua.reference,
      categoryId: dua.categoryId,
      tags: dua.tags,
      reminderTime: dua.reminderTime,
      saveTarget: dua.saveTarget,
      targetCount: dua.targetCount,
      createdAt: dua.createdAt,
      updatedAt: DateTime.now(),
    );
    await _hiveDatasource.updateCustomDua(model);
  }

  @override
  Future<void> deleteCustomDua(String id) async {
    await _hiveDatasource.deleteCustomDua(id);
  }

  @override
  Future<void> recordDuaRecitation(String duaId, {bool isCustom = false}) async {
    await _hiveDatasource.recordDuaRecitation(duaId, isCustom: isCustom);
  }

  @override
  Future<int> getRecitationStreak(String duaId, {bool isCustom = false}) async {
    return _hiveDatasource.getRecitationStreak(duaId, isCustom: isCustom);
  }

  @override
  Future<DateTime?> getLastRecitedAt(String duaId, {bool isCustom = false}) async {
    return _hiveDatasource.getLastRecitedAt(duaId, isCustom: isCustom);
  }

  @override
  Future<List<DuaEntity>> getRecentlyRead({int limit = 3}) async {
    final ids = await _hiveDatasource.getRecentlyReadDuaIds(limit: limit);
    if (ids.isEmpty) return [];

    final allBuiltIn = await _assetDatasource.getAllDuas();
    final allCustom = await _hiveDatasource.getCustomDuas();

    final result = <DuaEntity>[];
    for (final id in ids) {
      final builtInMatch = allBuiltIn.where((d) => d.id == id).firstOrNull;
      if (builtInMatch != null) {
        result.add(builtInMatch);
        continue;
      }
      final customMatch = allCustom.where((c) => c.id == id).firstOrNull;
      if (customMatch != null) {
        result.add(customMatch.toDuaEntity());
      }
    }
    return result;
  }
}
