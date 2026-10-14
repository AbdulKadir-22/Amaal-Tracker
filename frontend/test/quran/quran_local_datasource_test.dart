import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:amaal_tracker/constants/storage/storage_keys.dart';
import 'package:amaal_tracker/features/quran/data/datasources/quran_database.dart';
import 'package:amaal_tracker/features/quran/data/datasources/quran_local_datasource.dart';
import 'package:amaal_tracker/features/quran/data/models/bookmark_model.dart';
import 'package:amaal_tracker/features/quran/data/models/reading_progress_model.dart';
import 'package:amaal_tracker/features/quran/data/models/reading_session_model.dart';

class _TestQuranDatabase extends QuranDatabase {
  final Database _testDb;
  _TestQuranDatabase(this._testDb) : super.internal();

  @override
  Future<Database> get database async => _testDb;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;
  late Database db;
  late QuranLocalDatasource datasource;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('quran_test_');

    // Init Hive in temp directory
    Hive.init(tempDir.path);
    if (!Hive.isAdapterRegistered(60)) {
      Hive.registerAdapter(BookmarkModelAdapter());
    }
    if (!Hive.isAdapterRegistered(61)) {
      Hive.registerAdapter(ReadingProgressModelAdapter());
    }
    if (!Hive.isAdapterRegistered(62)) {
      Hive.registerAdapter(ReadingSessionModelAdapter());
    }

    await Hive.openBox<BookmarkModel>(StorageKeys.quranBookmarksBox);
    await Hive.openBox<ReadingProgressModel>(StorageKeys.quranProgressBox);
    await Hive.openBox<ReadingSessionModel>(StorageKeys.quranSessionsBox);

    // Copy assets/db/quran.db to temp location to test real SQLite database
    final assetDbFile = File(join(Directory.current.path, 'assets', 'db', 'quran.db'));
    final testDbPath = join(tempDir.path, 'quran.db');
    await assetDbFile.copy(testDbPath);

    db = await databaseFactory.openDatabase(testDbPath, options: OpenDatabaseOptions(readOnly: true));
    final quranDb = _TestQuranDatabase(db);
    datasource = QuranLocalDatasourceImpl(database: quranDb);
  });

  tearDown(() async {
    await db.close();
    await Hive.close();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('Surah 1 returns 7 ayahs', () async {
    final ayahs = await datasource.getAyahsBySurah(1);
    expect(ayahs.length, 7);
    expect(ayahs.first.ayahNumber, 1);
    expect(ayahs.last.ayahNumber, 7);
  });

  test('getAyahsByJuz(30) is non-empty', () async {
    final ayahs = await datasource.getAyahsByJuz(30);
    expect(ayahs.isNotEmpty, true);
    expect(ayahs.every((a) => a.juz == 30), true);
  });

  test('Bookmark add/remove round-trips', () async {
    const bookmark = BookmarkModel(
      id: 'bm-1',
      surahId: 1,
      ayahNumber: 1,
      page: 1,
      note: 'Opening ayah',
      createdAtIso: '2026-10-13T12:00:00.000Z',
    );

    // Initially not bookmarked
    expect(await datasource.isBookmarked(1, 1), false);
    expect((await datasource.getBookmarks()).isEmpty, true);

    // Add bookmark
    await datasource.addBookmark(bookmark);
    expect(await datasource.isBookmarked(1, 1), true);
    var bookmarks = await datasource.getBookmarks();
    expect(bookmarks.length, 1);
    expect(bookmarks.first.id, 'bm-1');
    expect(bookmarks.first.note, 'Opening ayah');

    // Remove bookmark
    await datasource.removeBookmark('bm-1');
    expect(await datasource.isBookmarked(1, 1), false);
    bookmarks = await datasource.getBookmarks();
    expect(bookmarks.isEmpty, true);
  });
}
