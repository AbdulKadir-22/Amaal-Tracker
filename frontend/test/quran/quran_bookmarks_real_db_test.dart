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
import 'package:amaal_tracker/features/quran/data/repositories/quran_repository_impl.dart';
import 'package:amaal_tracker/features/quran/domain/entities/bookmark_entity.dart';
import 'package:amaal_tracker/features/quran/domain/usecases/add_bookmark_usecase.dart';
import 'package:amaal_tracker/features/quran/domain/usecases/get_ayah_usecase.dart';
import 'package:amaal_tracker/features/quran/domain/usecases/get_bookmarks_usecase.dart';
import 'package:amaal_tracker/features/quran/domain/usecases/get_surahs_usecase.dart';
import 'package:amaal_tracker/features/quran/domain/usecases/remove_bookmark_usecase.dart';
import 'package:amaal_tracker/features/quran/presentation/providers/bookmark_provider.dart';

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
  late QuranRepositoryImpl repository;
  late BookmarkNotifier notifier;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('quran_bookmarks_real_db_test_');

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

    final assetDbFile = File(join(Directory.current.path, 'assets', 'db', 'quran.db'));
    final testDbPath = join(tempDir.path, 'quran.db');
    await assetDbFile.copy(testDbPath);

    db = await databaseFactory.openDatabase(testDbPath, options: OpenDatabaseOptions(readOnly: true));
    final quranDb = _TestQuranDatabase(db);
    final datasource = QuranLocalDatasourceImpl(database: quranDb);
    repository = QuranRepositoryImpl(localDatasource: datasource);

    notifier = BookmarkNotifier(
      getBookmarksUsecase: GetBookmarksUsecase(repository),
      addBookmarkUsecase: AddBookmarkUsecase(repository),
      removeBookmarkUsecase: RemoveBookmarkUsecase(repository),
      getSurahsUsecase: GetSurahsUsecase(repository),
      getAyahUsecase: GetAyahUsecase(repository),
    );
  });

  tearDown(() async {
    await db.close();
    await Hive.close();
    if (tempDir.existsSync()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('bookmark view model for 2:255 resolves surah name and non-empty snippet', () async {
    // Add bookmark for 2:255
    await repository.addBookmark(
      BookmarkEntity(
        id: 'real_bm_2_255',
        surahId: 2,
        ayahNumber: 255,
        page: 42,
        createdAt: DateTime.now(),
      ),
    );

    // Load and enrich through BookmarkNotifier
    await notifier.load();

    expect(notifier.state.items.length, 1);
    final item = notifier.state.items.first;

    // Verify Surah Name without hardcoding or printing forbidden text
    expect(item.surahId, 2);
    expect(item.ayahNumber, 255);
    expect(item.surahNameTransliteration, startsWith('Al-Baqar'));
    expect(item.surahNameEnglish, isNotEmpty);
    expect(item.surahNameArabic, isNotEmpty);

    // Assert Arabic snippet is non-empty and has positive character length
    // (Do not print or log the text per token-safety rules)
    expect(item.arabicSnippet.isNotEmpty, isTrue);
    expect(item.arabicSnippet.length, greaterThan(10));
  });
}
