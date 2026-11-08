import '../entities/category_entity.dart';
import '../entities/custom_dua_entity.dart';
import '../entities/dua_entity.dart';

abstract class DuaRepository {
  Future<List<DuaEntity>> getDuas();
  Future<List<DuaEntity>> searchDuas(String query);
  Future<DuaEntity?> getDuaById(String id);
  Future<List<CategoryEntity>> getCategories();

  Future<List<DuaEntity>> getBookmarkedDuas();
  Future<List<DuaEntity>> getFavoriteDuas();
  Future<void> toggleBookmark(String duaId, {bool isCustom = false});
  Future<void> toggleFavorite(String duaId, {bool isCustom = false});

  Future<List<CustomDuaEntity>> getCustomDuas();
  Future<String> createCustomDua(CustomDuaEntity dua);
  Future<void> updateCustomDua(CustomDuaEntity dua);
  Future<void> deleteCustomDua(String id);

  Future<void> recordDuaRecitation(String duaId, {bool isCustom = false});
  Future<int> getRecitationStreak(String duaId, {bool isCustom = false});
  Future<DateTime?> getLastRecitedAt(String duaId, {bool isCustom = false});
  Future<List<DuaEntity>> getRecentlyRead({int limit = 3});
}
