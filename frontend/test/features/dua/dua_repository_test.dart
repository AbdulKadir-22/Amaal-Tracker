import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:amaal_tracker/constants/storage/storage_keys.dart';
import 'package:amaal_tracker/features/dua/data/datasources/dua_asset_datasource.dart';
import 'package:amaal_tracker/features/dua/data/datasources/dua_hive_datasource.dart';
import 'package:amaal_tracker/features/dua/data/models/custom_dua_hive_model.dart';
import 'package:amaal_tracker/features/dua/data/models/dua_recitation_hive_model.dart';
import 'package:amaal_tracker/features/dua/data/dua_hive_registrar.dart';
import 'package:amaal_tracker/features/dua/data/models/category_model.dart';
import 'package:amaal_tracker/features/dua/data/models/dua_model.dart';
import 'package:amaal_tracker/features/dua/data/repositories/dua_repository_impl.dart';
import 'package:amaal_tracker/features/dua/domain/entities/custom_dua_entity.dart';
import 'package:amaal_tracker/features/dua/domain/repositories/dua_repository.dart';

class _FakeAssetDatasource implements DuaAssetDatasource {
  final List<CategoryModel> _categories = [
    const CategoryModel(
      id: 'cat_1',
      name: 'Morning & Evening',
      iconKey: 'sun_moon',
      duaCount: 1,
      isPopular: true,
    ),
    const CategoryModel(
      id: 'cat_2',
      name: 'Daily Life',
      iconKey: 'home',
      duaCount: 1,
      isPopular: false,
    ),
  ];

  final List<DuaModel> _duas = [
    const DuaModel(
      id: 'dua_101',
      categoryId: 'cat_1',
      title: 'Dua for Guidance',
      arabicText: 'اللَّهُمَّ إِنِّي أَسْأَلُكَ الْهُدَى',
      transliteration: 'Allahumma inni as-alukal-huda',
      translation: 'O Allah, I ask You for guidance.',
      reference: 'Muslim 2721',
      sortOrder: 1,
    ),
    const DuaModel(
      id: 'dua_102',
      categoryId: 'cat_2',
      title: 'Dua for Ease',
      arabicText: 'رَبِّ اشْرَحْ لِي صَدْرِي',
      transliteration: 'Rabbish rah li sadri',
      translation: 'My Lord, expand for me my breast.',
      reference: 'Quran 20:25',
      sortOrder: 2,
    ),
  ];

  @override
  Future<List<CategoryModel>> getCategories() async => _categories;

  @override
  Future<List<DuaModel>> getAllDuas() async => _duas;

  @override
  Future<List<DuaModel>> getDuasByCategory(String categoryId) async =>
      _duas.where((d) => d.categoryId == categoryId).toList();

  @override
  Future<DuaModel?> getDuaById(String id) async =>
      _duas.where((d) => d.id == id).firstOrNull;

  @override
  Future<List<DuaModel>> searchDuas(String query) async {
    final q = query.toLowerCase();
    return _duas
        .where((d) =>
            d.title.toLowerCase().contains(q) ||
            d.translation.toLowerCase().contains(q) ||
            d.arabicText.contains(q))
        .toList();
  }
}

void main() {
  late Directory tempDir;
  late DuaAssetDatasource assetDatasource;
  late DuaHiveDatasource hiveDatasource;
  late DuaRepository repository;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('dua_repo_test_');
    Hive.init(tempDir.path);
    await DuaHiveRegistrar.registerAdaptersAndOpenBoxes();
  });

  setUp(() async {
    // Clear Hive boxes between tests
    await Hive.box<CustomDuaHiveModel>(StorageKeys.duaCustomBox).clear();
    await Hive.box<String>(StorageKeys.duaBookmarksBox).clear();
    await Hive.box<String>(StorageKeys.duaFavoritesBox).clear();
    await Hive.box<DuaRecitationHiveModel>(StorageKeys.duaRecitationsBox).clear();

    assetDatasource = _FakeAssetDatasource();
    hiveDatasource = DuaHiveDatasourceImpl();
    repository = DuaRepositoryImpl(
      assetDatasource: assetDatasource,
      hiveDatasource: hiveDatasource,
    );
  });

  tearDownAll(() async {
    await Hive.close();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  group('Seeding & Querying Built-in Duas & Categories', () {
    test('getCategories returns seeded categories', () async {
      final categories = await repository.getCategories();
      expect(categories.length, equals(2));
      expect(categories.first.name, equals('Morning & Evening'));
      expect(categories.first.isPopular, isTrue);
    });

    test('getDuas returns seeded built-in duas', () async {
      final duas = await repository.getDuas();
      expect(duas.length, equals(2));
      expect(duas.first.title, equals('Dua for Guidance'));
      expect(duas.first.arabicText, contains('الْهُدَى'));
    });

    test('getDuaById returns correct dua or null', () async {
      final dua = await repository.getDuaById('dua_101');
      expect(dua, isNotNull);
      expect(dua!.title, equals('Dua for Guidance'));

      final nonExistent = await repository.getDuaById('dua_999');
      expect(nonExistent, isNull);
    });

    test('searchDuas finds matches by title, arabic, translation', () async {
      final titleMatch = await repository.searchDuas('Guidance');
      expect(titleMatch.length, equals(1));
      expect(titleMatch.first.id, equals('dua_101'));

      final arabicMatch = await repository.searchDuas('اشْرَحْ');
      expect(arabicMatch.length, equals(1));
      expect(arabicMatch.first.id, equals('dua_102'));

      final translationMatch = await repository.searchDuas('expand');
      expect(translationMatch.length, equals(1));
      expect(translationMatch.first.id, equals('dua_102'));

      final noMatch = await repository.searchDuas('nonexistent');
      expect(noMatch, isEmpty);
    });
  });

  group('Bookmark & Favorite Toggling (Idempotency & Toggle behavior)', () {
    test('toggleBookmark toggles on and off without duplicate rows', () async {
      expect(await repository.getBookmarkedDuas(), isEmpty);

      // Toggle ON
      await repository.toggleBookmark('dua_101');
      var bookmarked = await repository.getBookmarkedDuas();
      expect(bookmarked.length, equals(1));
      expect(bookmarked.first.id, equals('dua_101'));

      // Toggle OFF
      await repository.toggleBookmark('dua_101');
      bookmarked = await repository.getBookmarkedDuas();
      expect(bookmarked, isEmpty);
    });

    test('toggleFavorite toggles on and off idempotently', () async {
      expect(await repository.getFavoriteDuas(), isEmpty);

      // Toggle ON
      await repository.toggleFavorite('dua_101');
      var favorites = await repository.getFavoriteDuas();
      expect(favorites.length, equals(1));

      // Toggle OFF
      await repository.toggleFavorite('dua_101');
      favorites = await repository.getFavoriteDuas();
      expect(favorites, isEmpty);
    });
  });

  group('Custom Dua CRUD Operations', () {
    test('create, update, get, and delete custom dua', () async {
      final now = DateTime.now();
      final entity = CustomDuaEntity(
        id: 'custom_test_1',
        title: 'Personal Gratitude',
        categoryId: 'cat_1',
        arabicText: 'الْحَمْدُ لِلَّهِ',
        translation: 'Praise be to Allah',
        tags: const ['gratitude', 'daily'],
        saveTarget: SaveTarget.myDuas,
        createdAt: now,
      );

      final id = await repository.createCustomDua(entity);
      expect(id, equals('custom_test_1'));

      final customDuas = await repository.getCustomDuas();
      expect(customDuas.length, equals(1));
      expect(customDuas.first.id, equals(id));
      expect(customDuas.first.title, equals('Personal Gratitude'));
      expect(customDuas.first.tags, equals(['gratitude', 'daily']));

      // Update
      final updatedEntity = CustomDuaEntity(
        id: id,
        title: 'Updated Personal Gratitude',
        categoryId: 'cat_1',
        arabicText: 'الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ',
        translation: 'Praise be to Allah, Lord of the worlds',
        tags: const ['gratitude', 'updated'],
        saveTarget: SaveTarget.myDuas,
        createdAt: now,
      );
      await repository.updateCustomDua(updatedEntity);

      final updatedList = await repository.getCustomDuas();
      expect(updatedList.first.title, equals('Updated Personal Gratitude'));
      expect(updatedList.first.tags, equals(['gratitude', 'updated']));

      // Delete
      await repository.deleteCustomDua(id);
      expect(await repository.getCustomDuas(), isEmpty);
    });
  });

  group('Recitation & Streak Calculation', () {
    test('streak is 0 for dua with no recitations', () async {
      final streak = await repository.getRecitationStreak('dua_101');
      expect(streak, equals(0));
      final lastRecited = await repository.getLastRecitedAt('dua_101');
      expect(lastRecited, isNull);
    });

    test('streak counts consecutive days correctly', () async {
      await repository.recordDuaRecitation('dua_101');
      final streak = await repository.getRecitationStreak('dua_101');
      expect(streak, equals(1));

      final lastRecited = await repository.getLastRecitedAt('dua_101');
      expect(lastRecited, isNotNull);
    });
  });
}
