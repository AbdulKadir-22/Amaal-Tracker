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
import 'package:amaal_tracker/features/quran/domain/usecases/add_bookmark_usecase.dart';
import 'package:amaal_tracker/features/quran/domain/usecases/get_juz_usecase.dart';
import 'package:amaal_tracker/features/quran/domain/usecases/get_page_ayahs_usecase.dart';
import 'package:amaal_tracker/features/quran/domain/usecases/get_surah_ayahs_usecase.dart';
import 'package:amaal_tracker/features/quran/domain/usecases/record_reading_session_usecase.dart';
import 'package:amaal_tracker/features/quran/domain/usecases/remove_bookmark_usecase.dart';
import 'package:amaal_tracker/features/quran/domain/usecases/update_reading_progress_usecase.dart';
import 'package:amaal_tracker/features/quran/presentation/providers/quran_reader_provider.dart';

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
  late QuranReaderNotifier notifier;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('quran_real_db_test_');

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

    notifier = QuranReaderNotifier(
      repository: repository,
      getSurahAyahsUsecase: GetSurahAyahsUsecase(repository),
      getPageAyahsUsecase: GetPageAyahsUsecase(repository),
      getJuzUsecase: GetJuzUsecase(repository),
      addBookmarkUsecase: AddBookmarkUsecase(repository),
      removeBookmarkUsecase: RemoveBookmarkUsecase(repository),
      recordReadingSessionUsecase: RecordReadingSessionUsecase(
        repository: repository,
        updateReadingProgressUsecase: UpdateReadingProgressUsecase(repository),
      ),
    );
  });

  tearDown(() async {
    await db.close();
    await Hive.close();
    if (tempDir.existsSync()) {
      await tempDir.delete(recursive: true);
    }
  });

  group('Quran Real Database Integration Tests', () {
    test('opening surah 1 yields 7 ayahs in ayah mode', () async {
      final ayahs = await repository.getAyahsBySurah(1);
      expect(ayahs.length, 7);
      expect(ayahs.first.surahId, 1);
      expect(ayahs.first.ayahNumber, 1);
      expect(ayahs.last.ayahNumber, 7);

      await notifier.openSurah(1);
      expect(notifier.state.ayahs.length, 7);
      expect(notifier.state.viewMode, ReaderViewMode.ayahList);
      expect(notifier.state.currentSurah?.id, 1);
    });

    test('page resolved for 2:1 matches the database page value', () async {
      final page = await repository.getPageForAyah(2, 1);
      expect(page, 2);

      final ayah = await repository.getAyah(2, 1);
      expect(ayah?.page, 2);
      expect(ayah?.surahId, 2);
      expect(ayah?.ayahNumber, 1);
    });
  });
}
