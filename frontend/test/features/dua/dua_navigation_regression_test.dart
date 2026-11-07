import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:amaal_tracker/app/di/providers.dart';
import 'package:amaal_tracker/features/dua/data/datasources/dua_asset_datasource.dart';
import 'package:amaal_tracker/features/dua/data/datasources/dua_hive_datasource.dart';
import 'package:amaal_tracker/features/dua/data/models/category_model.dart';
import 'package:amaal_tracker/features/dua/data/models/custom_dua_model.dart';
import 'package:amaal_tracker/features/dua/data/models/dua_model.dart';
import 'package:amaal_tracker/features/dua/data/repositories/dua_repository_impl.dart';
import 'package:amaal_tracker/features/dua/domain/entities/dua_entity.dart';
import 'package:amaal_tracker/features/dua/presentation/providers/dua_detail_provider.dart';

class _MockAssetDatasource implements DuaAssetDatasource {
  @override
  Future<List<CategoryModel>> getCategories() async => [];
  @override
  Future<List<DuaModel>> getAllDuas() async => [
        const DuaModel(
          id: 'dua_1',
          categoryId: 'cat_1',
          title: 'Built-in First Dua',
          arabicText: 'الأول',
          translation: 'First built-in dua',
        ),
        const DuaModel(
          id: 'dua_2',
          categoryId: 'cat_1',
          title: 'Built-in Second Dua',
          arabicText: 'الثاني',
          translation: 'Second built-in dua',
        ),
      ];
  @override
  Future<List<DuaModel>> getDuasByCategory(String categoryId) async => getAllDuas();
  @override
  Future<DuaModel?> getDuaById(String id) async {
    final duas = await getAllDuas();
    return duas.where((d) => d.id == id).firstOrNull;
  }
  @override
  Future<List<DuaModel>> searchDuas(String query) async => [];
}

class _MockHiveDatasource implements DuaHiveDatasource {
  final List<CustomDuaModel> _customDuas = [
    CustomDuaModel(
      id: 'custom_101',
      title: 'My Custom Dua A',
      categoryId: 'cat_1',
      arabicText: 'دعاء مخصص أ',
      translation: 'Custom Dua A translation',
      createdAt: DateTime.now(),
    ),
    CustomDuaModel(
      id: 'custom_102',
      title: 'My Custom Dua B',
      categoryId: 'cat_1',
      arabicText: 'دعاء مخصص ب',
      translation: 'Custom Dua B translation',
      createdAt: DateTime.now(),
    ),
  ];

  @override
  Future<List<CustomDuaModel>> getCustomDuas() async => _customDuas;
  @override
  Future<String> createCustomDua(CustomDuaModel dua) async => dua.id;
  @override
  Future<void> updateCustomDua(CustomDuaModel dua) async {}
  @override
  Future<void> deleteCustomDua(String id) async {}
  @override
  Future<Set<String>> getBookmarkedDuaIds() async => {};
  @override
  Future<Set<String>> getFavoriteDuaIds() async => {};
  @override
  Future<void> toggleBookmark(String duaId, {bool isCustom = false}) async {}
  @override
  Future<void> toggleFavorite(String duaId, {bool isCustom = false}) async {}
  @override
  Future<void> recordDuaRecitation(String duaId, {bool isCustom = false}) async {}
  @override
  Future<int> getRecitationStreak(String duaId, {bool isCustom = false}) async => 0;
  @override
  Future<DateTime?> getLastRecitedAt(String duaId, {bool isCustom = false}) async => null;
  @override
  Future<List<String>> getRecentlyReadDuaIds({int limit = 3}) async => [];
  @override
  Future<void> checkAndMigrateFromSqlite() async {}
}

void main() {
  group('Regression Test: Custom Dua Detail & Prev/Next Navigation (Bug D1)', () {
    late ProviderContainer container;
    late List<DuaEntity> customSiblings;

    setUp(() async {
      final assetDs = _MockAssetDatasource();
      final hiveDs = _MockHiveDatasource();
      final repo = DuaRepositoryImpl(assetDatasource: assetDs, hiveDatasource: hiveDs);

      container = ProviderContainer(
        overrides: [
          duaRepositoryProvider.overrideWithValue(repo),
        ],
      );

      final customDuas = await hiveDs.getCustomDuas();
      customSiblings = customDuas.map((c) => c.toDuaEntity()).toList();
    });

    tearDown(() {
      container.dispose();
    });

    test('Tapping second custom dua opens second custom dua (not the first!)', () {
      final secondCustomDua = customSiblings[1]; // custom_102
      expect(secondCustomDua.id, equals('custom_102'));
      expect(secondCustomDua.title, equals('My Custom Dua B'));

      final arg = DuaDetailArg(
        duaId: secondCustomDua.id,
        siblingList: customSiblings,
      );

      final detailState = container.read(duaDetailNotifierProvider(arg));

      // Must open Custom Dua B, NOT Custom Dua A or Built-in Dua 1
      expect(detailState.dua.id, equals('custom_102'));
      expect(detailState.dua.title, equals('My Custom Dua B'));
      expect(detailState.currentIndex, equals(1));
      expect(detailState.hasPrevious, isTrue);
      expect(detailState.hasNext, isFalse);
    });

    test('Navigating previous in custom sibling list moves to first custom dua', () {
      final secondCustomDua = customSiblings[1];
      final arg = DuaDetailArg(
        duaId: secondCustomDua.id,
        siblingList: customSiblings,
      );

      final notifier = container.read(duaDetailNotifierProvider(arg).notifier);
      expect(container.read(duaDetailNotifierProvider(arg)).currentIndex, equals(1));

      notifier.goToPrevious();

      final updatedState = container.read(duaDetailNotifierProvider(arg));
      expect(updatedState.currentIndex, equals(0));
      expect(updatedState.dua.id, equals('custom_101'));
      expect(updatedState.dua.title, equals('My Custom Dua A'));
      expect(updatedState.hasPrevious, isFalse);
      expect(updatedState.hasNext, isTrue);
    });
  });
}
