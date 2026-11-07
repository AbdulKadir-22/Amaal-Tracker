import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:amaal_tracker/features/dua/data/datasources/dua_asset_datasource.dart';

class _TestAssetBundle extends CachingAssetBundle {
  final Map<String, String> files;

  _TestAssetBundle(this.files);

  @override
  Future<String> loadString(String key, {bool cache = true}) async {
    if (files.containsKey(key)) {
      return files[key]!;
    }
    throw FlutterError('Unable to load asset: $key');
  }

  @override
  Future<ByteData> load(String key) async {
    final str = await loadString(key);
    final encoded = utf8.encode(str);
    return ByteData.view(Uint8List.fromList(encoded).buffer);
  }
}

void main() {
  group('DuaAssetDatasource Unit Tests', () {
    test('Loads manifest, categories and category dua files with manifest-driven loader', () async {
      final mockFiles = {
        'assets/data/duas/manifest.json': jsonEncode({
          'schemaVersion': 1,
          'dataVersion': 1,
          'categoriesFile': 'categories.json',
          'duaFiles': [
            'duas_morning.json',
            'duas_evening.json',
          ],
        }),
        'assets/data/duas/categories.json': jsonEncode([
          {
            'id': 'cat_morning',
            'name': 'Morning',
            'iconKey': 'sun',
            'isPopular': true,
            'sortOrder': 1,
          },
          {
            'id': 'cat_evening',
            'name': 'Evening',
            'iconKey': 'moon',
            'isPopular': false,
            'sortOrder': 2,
          },
        ]),
        'assets/data/duas/duas_morning.json': jsonEncode([
          {
            'id': 'morning_001',
            'categoryId': 'cat_morning',
            'title': 'Morning Dua 1',
            'arabic': 'أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ',
            'transliteration': 'Asbahna wa asbahal mulku lillah',
            'translation': 'We have reached the morning and the dominion belongs to Allah.',
            'reference': 'Muslim',
            'sortOrder': 1,
          },
        ]),
        'assets/data/duas/duas_evening.json': jsonEncode([
          {
            'id': 'evening_001',
            'categoryId': 'cat_evening',
            'title': 'Evening Dua 1',
            'arabic': 'أَمْسَيْنَا وَأَمْسَى الْمُلْكُ لِلَّهِ',
            'transliteration': 'Amsayna wa amsal mulku lillah',
            'translation': 'We have reached the evening and the dominion belongs to Allah.',
            'reference': 'Muslim',
            'sortOrder': 2,
          },
        ]),
      };

      final bundle = _TestAssetBundle(mockFiles);
      final datasource = DuaAssetDatasourceImpl(bundle: bundle);

      final categories = await datasource.getCategories();
      expect(categories.length, equals(2));
      expect(categories[0].id, equals('cat_morning'));
      expect(categories[0].name, equals('Morning'));
      expect(categories[1].id, equals('cat_evening'));

      final allDuas = await datasource.getAllDuas();
      expect(allDuas.length, equals(2));
      expect(allDuas[0].id, equals('morning_001'));
      expect(allDuas[1].id, equals('evening_001'));

      final morningDuas = await datasource.getDuasByCategory('cat_morning');
      expect(morningDuas.length, equals(1));
      expect(morningDuas[0].id, equals('morning_001'));
    });

    test('Gracefully skips malformed entries without crashing', () async {
      final mockFiles = {
        'assets/data/duas/manifest.json': jsonEncode({
          'schemaVersion': 1,
          'dataVersion': 1,
          'categoriesFile': 'categories.json',
          'duaFiles': ['duas_test.json'],
        }),
        'assets/data/duas/categories.json': jsonEncode([
          {
            'id': 'cat_test',
            'name': 'Test',
            'iconKey': 'star',
          },
        ]),
        'assets/data/duas/duas_test.json': jsonEncode([
          {
            'id': 'valid_1',
            'categoryId': 'cat_test',
            'title': 'Valid Dua',
            'arabic': 'الحمد لله',
            'translation': 'Praise be to Allah',
          },
          'this is a corrupt entry string not an object',
          {
            'id': 'valid_2',
            'categoryId': 'cat_test',
            'title': 'Valid Dua 2',
            'arabic': 'الله أكبر',
            'translation': 'Allah is the Greatest',
          },
        ]),
      };

      final bundle = _TestAssetBundle(mockFiles);
      final datasource = DuaAssetDatasourceImpl(bundle: bundle);

      final duas = await datasource.getAllDuas();
      expect(duas.length, equals(2));
      expect(duas[0].id, equals('valid_1'));
      expect(duas[1].id, equals('valid_2'));
    });

    test('Search index queries across title, translation, transliteration and arabic', () async {
      final mockFiles = {
        'assets/data/duas/manifest.json': jsonEncode({
          'schemaVersion': 1,
          'dataVersion': 1,
          'categoriesFile': 'categories.json',
          'duaFiles': ['duas_search.json'],
        }),
        'assets/data/duas/categories.json': jsonEncode([]),
        'assets/data/duas/duas_search.json': jsonEncode([
          {
            'id': 'dua_search_1',
            'categoryId': 'cat_1',
            'title': 'Morning Sunshine',
            'arabic': 'اللهم',
            'transliteration': 'Allahumma',
            'translation': 'O Allah protect us',
          },
        ]),
      };

      final bundle = _TestAssetBundle(mockFiles);
      final datasource = DuaAssetDatasourceImpl(bundle: bundle);

      expect((await datasource.searchDuas('sunshine')).length, equals(1));
      expect((await datasource.searchDuas('protect')).length, equals(1));
      expect((await datasource.searchDuas('Allahumma')).length, equals(1));
      expect((await datasource.searchDuas('اللهم')).length, equals(1));
      expect((await datasource.searchDuas('nonexistent')).length, equals(0));
    });
  });
}
