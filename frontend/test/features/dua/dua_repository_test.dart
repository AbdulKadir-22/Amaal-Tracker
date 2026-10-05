import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:amaal_tracker/features/dua/data/datasources/dua_database.dart';
import 'package:amaal_tracker/features/dua/data/datasources/dua_local_datasource.dart';
import 'package:amaal_tracker/features/dua/data/repositories/dua_repository_impl.dart';
import 'package:amaal_tracker/features/dua/domain/entities/custom_dua_entity.dart';
import 'package:amaal_tracker/features/dua/domain/repositories/dua_repository.dart';

void main() {
  late Database db;
  late DuaLocalDatasource localDatasource;
  late DuaRepository repository;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    db = await databaseFactory.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, version) async {
          await db.execute('''
            CREATE TABLE categories (
              id INTEGER PRIMARY KEY,
              name TEXT NOT NULL,
              icon_key TEXT NOT NULL,
              dua_count INTEGER NOT NULL DEFAULT 0,
              is_popular INTEGER NOT NULL DEFAULT 0
            );
          ''');

          await db.execute('''
            CREATE TABLE duas (
              id INTEGER PRIMARY KEY,
              category_id INTEGER NOT NULL REFERENCES categories(id),
              title TEXT NOT NULL,
              arabic_text TEXT NOT NULL,
              transliteration TEXT,
              translation TEXT NOT NULL,
              reference TEXT,
              arabic_audio_url TEXT,
              translation_audio_url TEXT,
              sort_order INTEGER NOT NULL DEFAULT 0
            );
          ''');

          await db.execute('''
            CREATE TABLE custom_duas (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              title TEXT,
              arabic_text TEXT NOT NULL,
              transliteration TEXT,
              translation TEXT,
              reference TEXT,
              category_id INTEGER REFERENCES categories(id),
              tags TEXT,
              reminder_time TEXT,
              save_target TEXT NOT NULL,
              target_count INTEGER,
              created_at TEXT NOT NULL
            );
          ''');

          await db.execute('''
            CREATE TABLE bookmarks (
              dua_id INTEGER NOT NULL,
              is_custom INTEGER NOT NULL DEFAULT 0,
              created_at TEXT NOT NULL,
              PRIMARY KEY (dua_id, is_custom)
            );
          ''');

          await db.execute('''
            CREATE TABLE favorites (
              dua_id INTEGER NOT NULL,
              is_custom INTEGER NOT NULL DEFAULT 0,
              created_at TEXT NOT NULL,
              PRIMARY KEY (dua_id, is_custom)
            );
          ''');

          await db.execute('''
            CREATE TABLE recitations (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              dua_id INTEGER NOT NULL,
              is_custom INTEGER NOT NULL DEFAULT 0,
              recited_at TEXT NOT NULL
            );
          ''');

          // Seed test data
          await db.insert('categories', {
            'id': 1,
            'name': 'Morning & Evening',
            'icon_key': 'sun_moon',
            'dua_count': 2,
            'is_popular': 1,
          });

          await db.insert('duas', {
            'id': 101,
            'category_id': 1,
            'title': 'Dua for Guidance',
            'arabic_text': 'اللَّهُمَّ إِنِّي أَسْأَلُكَ الْهُدَى',
            'transliteration': 'Allahumma inni as-alukal-huda',
            'translation': 'O Allah, I ask You for guidance.',
            'reference': 'Muslim 2721',
            'sort_order': 1,
          });
        },
      ),
    );

    final mockDuaDb = _MockDuaDatabase(db);
    localDatasource = DuaLocalDatasourceImpl(mockDuaDb);
    repository = DuaRepositoryImpl(localDatasource: localDatasource);
  });

  tearDown(() async {
    await db.close();
  });

  group('Seeding & Querying Built-in Duas & Categories', () {
    test('getCategories returns seeded categories', () async {
      final categories = await repository.getCategories();
      expect(categories.length, equals(1));
      expect(categories.first.name, equals('Morning & Evening'));
      expect(categories.first.isPopular, isTrue);
    });

    test('getDuas returns seeded built-in duas', () async {
      final duas = await repository.getDuas();
      expect(duas.length, equals(1));
      expect(duas.first.title, equals('Dua for Guidance'));
      expect(duas.first.arabicText, contains('الْهُدَى'));
    });

    test('getDuaById returns correct dua or null', () async {
      final dua = await repository.getDuaById(101);
      expect(dua, isNotNull);
      expect(dua!.id, equals(101));

      final nonExistent = await repository.getDuaById(999);
      expect(nonExistent, isNull);
    });

    test('searchDuas matches title, arabicText, or translation', () async {
      final titleMatch = await repository.searchDuas('Guidance');
      expect(titleMatch.length, equals(1));

      final arabicMatch = await repository.searchDuas('أَسْأَلُكَ');
      expect(arabicMatch.length, equals(1));

      final translationMatch = await repository.searchDuas('ask You');
      expect(translationMatch.length, equals(1));

      final noMatch = await repository.searchDuas('nonexistent text');
      expect(noMatch, isEmpty);
    });
  });

  group('Bookmark & Favorite Toggling (Idempotency & Toggle behavior)', () {
    test('toggleBookmark toggles on and off without duplicate rows', () async {
      expect(await repository.getBookmarkedDuas(), isEmpty);

      // Toggle ON
      await repository.toggleBookmark(101);
      var bookmarked = await repository.getBookmarkedDuas();
      expect(bookmarked.length, equals(1));
      expect(bookmarked.first.id, equals(101));

      // Toggle OFF
      await repository.toggleBookmark(101);
      bookmarked = await repository.getBookmarkedDuas();
      expect(bookmarked, isEmpty);
    });

    test('toggleFavorite toggles on and off idempotently', () async {
      expect(await repository.getFavoriteDuas(), isEmpty);

      // Toggle ON
      await repository.toggleFavorite(101);
      var favorites = await repository.getFavoriteDuas();
      expect(favorites.length, equals(1));

      // Toggle OFF
      await repository.toggleFavorite(101);
      favorites = await repository.getFavoriteDuas();
      expect(favorites, isEmpty);
    });
  });

  group('Custom Dua CRUD Operations', () {
    test('create, update, get, and delete custom dua', () async {
      final now = DateTime.now();
      final entity = CustomDuaEntity(
        title: 'Personal Gratitude',
        categoryId: 1,
        arabicText: 'الْحَمْدُ لِلَّهِ',
        translation: 'Praise be to Allah',
        tags: const ['gratitude', 'daily'],
        saveTarget: SaveTarget.myDuas,
        createdAt: now,
      );

      final id = await repository.createCustomDua(entity);
      expect(id, greaterThan(0));

      final customDuas = await repository.getCustomDuas();
      expect(customDuas.length, equals(1));
      expect(customDuas.first.id, equals(id));
      expect(customDuas.first.title, equals('Personal Gratitude'));
      expect(customDuas.first.tags, equals(['gratitude', 'daily']));

      // Update
      final updatedEntity = CustomDuaEntity(
        id: id,
        title: 'Updated Personal Gratitude',
        categoryId: 1,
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
      final streak = await repository.getRecitationStreak(101);
      expect(streak, equals(0));
      final lastRecited = await repository.getLastRecitedAt(101);
      expect(lastRecited, isNull);
    });

    test('streak counts consecutive days correctly and breaks on missed day', () async {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day, 10, 0);
      final yesterday = today.subtract(const Duration(days: 1));
      final twoDaysAgo = today.subtract(const Duration(days: 2));
      final fourDaysAgo = today.subtract(const Duration(days: 4)); // gap at 3 days ago

      // Insert recitations for 4 days ago, 2 days ago, yesterday, today
      await db.insert('recitations', {
        'dua_id': 101,
        'is_custom': 0,
        'recited_at': fourDaysAgo.toIso8601String(),
      });
      await db.insert('recitations', {
        'dua_id': 101,
        'is_custom': 0,
        'recited_at': twoDaysAgo.toIso8601String(),
      });
      await db.insert('recitations', {
        'dua_id': 101,
        'is_custom': 0,
        'recited_at': yesterday.toIso8601String(),
      });
      await db.insert('recitations', {
        'dua_id': 101,
        'is_custom': 0,
        'recited_at': today.toIso8601String(),
      });

      final streak = await repository.getRecitationStreak(101);
      // today, yesterday, 2 days ago = 3 consecutive days. 3 days ago missing -> streak stops at 3.
      expect(streak, equals(3));

      final lastRecited = await repository.getLastRecitedAt(101);
      expect(lastRecited, isNotNull);
      expect(lastRecited!.year, equals(today.year));
      expect(lastRecited.day, equals(today.day));
    });
  });
}

class _MockDuaDatabase implements DuaDatabase {
  final Database _db;
  _MockDuaDatabase(this._db);

  @override
  Future<Database> get database async => _db;

  @override
  Future<void> close() async => await _db.close();
}
