import '../../domain/entities/category_entity.dart';
import '../../domain/entities/custom_dua_entity.dart';
import '../../domain/entities/dua_entity.dart';
import '../../domain/repositories/dua_repository.dart';
import '../datasources/dua_local_datasource.dart';
import '../models/custom_dua_model.dart';

class DuaRepositoryImpl implements DuaRepository {
  final DuaLocalDatasource localDatasource;

  DuaRepositoryImpl({required this.localDatasource});

  @override
  Future<List<DuaEntity>> getDuas() async {
    return await localDatasource.getDuas();
  }

  @override
  Future<List<DuaEntity>> searchDuas(String query) async {
    return await localDatasource.searchDuas(query);
  }

  @override
  Future<DuaEntity?> getDuaById(int id) async {
    return await localDatasource.getDuaById(id);
  }

  @override
  Future<List<CategoryEntity>> getCategories() async {
    return await localDatasource.getCategories();
  }

  @override
  Future<List<DuaEntity>> getBookmarkedDuas() async {
    return await localDatasource.getBookmarkedDuas();
  }

  @override
  Future<List<DuaEntity>> getFavoriteDuas() async {
    return await localDatasource.getFavoriteDuas();
  }

  @override
  Future<void> toggleBookmark(int duaId, {bool isCustom = false}) async {
    await localDatasource.toggleBookmark(duaId, isCustom: isCustom);
  }

  @override
  Future<void> toggleFavorite(int duaId, {bool isCustom = false}) async {
    await localDatasource.toggleFavorite(duaId, isCustom: isCustom);
  }

  @override
  Future<List<CustomDuaEntity>> getCustomDuas() async {
    return await localDatasource.getCustomDuas();
  }

  @override
  Future<int> createCustomDua(CustomDuaEntity dua) async {
    final model = CustomDuaModel(
      id: dua.id,
      title: dua.title,
      arabicText: dua.arabicText,
      translation: dua.translation,
      categoryId: dua.categoryId,
      tags: dua.tags,
      reminderTime: dua.reminderTime,
      saveTarget: dua.saveTarget,
      targetCount: dua.targetCount,
      createdAt: dua.createdAt,
    );
    return await localDatasource.createCustomDua(model);
  }

  @override
  Future<void> updateCustomDua(CustomDuaEntity dua) async {
    final model = CustomDuaModel(
      id: dua.id,
      title: dua.title,
      arabicText: dua.arabicText,
      translation: dua.translation,
      categoryId: dua.categoryId,
      tags: dua.tags,
      reminderTime: dua.reminderTime,
      saveTarget: dua.saveTarget,
      targetCount: dua.targetCount,
      createdAt: dua.createdAt,
    );
    await localDatasource.updateCustomDua(model);
  }

  @override
  Future<void> deleteCustomDua(int id) async {
    await localDatasource.deleteCustomDua(id);
  }

  @override
  Future<void> recordDuaRecitation(int duaId, {bool isCustom = false}) async {
    await localDatasource.recordDuaRecitation(duaId, isCustom: isCustom);
  }

  @override
  Future<int> getRecitationStreak(int duaId, {bool isCustom = false}) async {
    return await localDatasource.getRecitationStreak(duaId, isCustom: isCustom);
  }

  @override
  Future<DateTime?> getLastRecitedAt(int duaId, {bool isCustom = false}) async {
    return await localDatasource.getLastRecitedAt(duaId, isCustom: isCustom);
  }

  @override
  Future<List<DuaEntity>> getRecentlyRead({int limit = 3}) async {
    return await localDatasource.getRecentlyRead(limit: limit);
  }
}
