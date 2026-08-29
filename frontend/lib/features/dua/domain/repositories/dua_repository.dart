import '../entities/category_entity.dart';
import '../entities/custom_dua_entity.dart';
import '../entities/dua_entity.dart';

abstract class DuaRepository {
  Future<List<DuaEntity>> getDuas();
  Future<List<DuaEntity>> searchDuas(String query);
  Future<DuaEntity?> getDuaById(int id);
  Future<List<CategoryEntity>> getCategories();

  Future<List<DuaEntity>> getBookmarkedDuas();
  Future<List<DuaEntity>> getFavoriteDuas();
  Future<void> toggleBookmark(int duaId, {bool isCustom = false});
  Future<void> toggleFavorite(int duaId, {bool isCustom = false});

  Future<List<CustomDuaEntity>> getCustomDuas();
  Future<int> createCustomDua(CustomDuaEntity dua);
  Future<void> updateCustomDua(CustomDuaEntity dua);
  Future<void> deleteCustomDua(int id);

  Future<void> recordDuaRecitation(int duaId, {bool isCustom = false});
  Future<int> getRecitationStreak(int duaId, {bool isCustom = false});
  Future<DateTime?> getLastRecitedAt(int duaId, {bool isCustom = false});
  Future<List<DuaEntity>> getRecentlyRead({int limit = 3});
}
