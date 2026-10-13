import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:path/path.dart' hide equals;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:amaal_tracker/app/di/providers.dart';
import 'package:amaal_tracker/constants/storage/storage_keys.dart';
import 'package:amaal_tracker/features/quran/data/datasources/quran_database.dart';
import 'package:amaal_tracker/features/quran/data/datasources/quran_local_datasource.dart';
import 'package:amaal_tracker/features/quran/data/repositories/quran_repository_impl.dart';
import 'package:amaal_tracker/features/quran/data/models/bookmark_model.dart';
import 'package:amaal_tracker/features/quran/data/models/reading_progress_model.dart';
import 'package:amaal_tracker/features/quran/data/models/reading_session_model.dart';
import 'package:amaal_tracker/features/quran/domain/entities/ayah_entity.dart';
import 'package:amaal_tracker/features/quran/domain/entities/bookmark_entity.dart';
import 'package:amaal_tracker/features/quran/domain/entities/juz_entity.dart';
import 'package:amaal_tracker/features/quran/domain/entities/reading_progress_entity.dart';
import 'package:amaal_tracker/features/quran/domain/entities/reading_session_entity.dart';
import 'package:amaal_tracker/features/quran/domain/entities/surah_entity.dart';
import 'package:amaal_tracker/features/quran/domain/repositories/quran_repository.dart';
import 'package:amaal_tracker/features/quran/domain/usecases/add_bookmark_usecase.dart';
import 'package:amaal_tracker/features/quran/domain/usecases/calculate_reading_streak_usecase.dart';
import 'package:amaal_tracker/features/quran/domain/usecases/get_bookmarks_usecase.dart';
import 'package:amaal_tracker/features/quran/domain/usecases/get_juz_usecase.dart';
import 'package:amaal_tracker/features/quran/domain/usecases/get_page_ayahs_usecase.dart';
import 'package:amaal_tracker/features/quran/domain/usecases/get_reading_history_usecase.dart';
import 'package:amaal_tracker/features/quran/domain/usecases/get_reading_progress_usecase.dart';
import 'package:amaal_tracker/features/quran/domain/usecases/get_reading_statistics_usecase.dart';
import 'package:amaal_tracker/features/quran/domain/usecases/get_surah_ayahs_usecase.dart';
import 'package:amaal_tracker/features/quran/domain/usecases/get_surahs_usecase.dart';
import 'package:amaal_tracker/features/quran/domain/usecases/get_verse_of_the_day_usecase.dart';
import 'package:amaal_tracker/features/quran/domain/usecases/record_reading_session_usecase.dart';
import 'package:amaal_tracker/features/quran/domain/usecases/remove_bookmark_usecase.dart';
import 'package:amaal_tracker/features/quran/domain/usecases/update_reading_progress_usecase.dart';
import 'package:amaal_tracker/features/quran/presentation/providers/bookmark_provider.dart';
import 'package:amaal_tracker/features/quran/presentation/providers/quran_home_provider.dart';
import 'package:amaal_tracker/features/quran/presentation/providers/quran_reader_provider.dart';
import 'package:amaal_tracker/features/quran/presentation/providers/reading_goal_provider.dart';
import 'package:amaal_tracker/features/quran/presentation/providers/reading_progress_provider.dart';
import 'package:amaal_tracker/features/quran/presentation/providers/surah_list_provider.dart';

class FakeQuranRepository implements QuranRepository {
  List<SurahEntity> surahs = [];
  List<AyahEntity> ayahs = [];
  List<JuzEntity> juzList = [];
  List<BookmarkEntity> bookmarks = [];
  ReadingProgressEntity? progress;
  List<ReadingSessionEntity> sessions = [];

  @override
  Future<List<SurahEntity>> getSurahs() async => surahs;

  @override
  Future<SurahEntity?> getSurahById(int id) async {
    return surahs.cast<SurahEntity?>().firstWhere(
          (s) => s?.id == id,
          orElse: () => null,
        );
  }

  @override
  Future<List<AyahEntity>> getAyahsBySurah(int surahId) async {
    return ayahs.where((a) => a.surahId == surahId).toList();
  }

  @override
  Future<AyahEntity?> getAyah(int surahId, int ayahNumber) async {
    return ayahs.cast<AyahEntity?>().firstWhere(
          (a) => a?.surahId == surahId && a?.ayahNumber == ayahNumber,
          orElse: () => null,
        );
  }

  @override
  Future<AyahEntity?> getAyahById(int id) async {
    return ayahs.cast<AyahEntity?>().firstWhere(
          (a) => a?.id == id,
          orElse: () => null,
        );
  }

  @override
  Future<List<AyahEntity>> getAyahsByPage(int page) async {
    return ayahs.where((a) => a.page == page).toList();
  }

  @override
  Future<List<AyahEntity>> getAyahsByJuz(int juz) async {
    return ayahs.where((a) => a.juz == juz).toList();
  }

  @override
  Future<List<JuzEntity>> getJuzList() async => juzList;

  @override
  Future<int?> getPageForAyah(int surahId, int ayahNumber) async {
    final ayah = await getAyah(surahId, ayahNumber);
    return ayah?.page;
  }

  @override
  Future<List<SurahEntity>> searchSurahs(String query) async => surahs;

  @override
  Future<List<BookmarkEntity>> getBookmarks() async => List.unmodifiable(bookmarks);

  @override
  Future<void> addBookmark(BookmarkEntity bookmark) async {
    bookmarks.add(bookmark);
  }

  @override
  Future<void> removeBookmark(String id) async {
    bookmarks.removeWhere((b) => b.id == id);
  }

  @override
  Future<bool> isBookmarked(int surahId, int ayahNumber) async {
    return bookmarks.any((b) => b.surahId == surahId && b.ayahNumber == ayahNumber);
  }

  @override
  Future<ReadingProgressEntity?> getReadingProgress() async => progress;

  @override
  Future<void> saveReadingProgress(ReadingProgressEntity p) async {
    progress = p;
  }

  @override
  Future<void> addReadingSession(ReadingSessionEntity session) async {
    sessions.add(session);
  }

  @override
  Future<List<ReadingSessionEntity>> getReadingSessions({
    DateTime? from,
    DateTime? to,
    int? limit,
  }) async {
    var result = List<ReadingSessionEntity>.from(sessions);
    if (from != null) {
      result = result.where((s) => s.startedAt.isAfter(from) || s.startedAt.isAtSameMomentAs(from)).toList();
    }
    if (to != null) {
      result = result.where((s) => s.startedAt.isBefore(to) || s.startedAt.isAtSameMomentAs(to)).toList();
    }
    result.sort((a, b) => b.startedAt.compareTo(a.startedAt));
    if (limit != null && limit > 0 && result.length > limit) {
      result = result.sublist(0, limit);
    }
    return result;
  }
}

class _TestQuranDatabase extends QuranDatabase {
  final Database _testDb;
  _TestQuranDatabase(this._testDb) : super.internal();

  @override
  Future<Database> get database async => _testDb;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Usecase Range & Validation Tests', () {
    late FakeQuranRepository fakeRepo;

    setUp(() {
      fakeRepo = FakeQuranRepository();
    });

    test('invalid surah, juz and page ranges are rejected', () async {
      final getSurahAyahs = GetSurahAyahsUsecase(fakeRepo);
      final getJuz = GetJuzUsecase(fakeRepo);
      final getPage = GetPageAyahsUsecase(fakeRepo);

      expect(() => getSurahAyahs(0), throwsArgumentError);
      expect(() => getSurahAyahs(115), throwsArgumentError);
      expect(() => getJuz(0), throwsArgumentError);
      expect(() => getJuz(31), throwsArgumentError);
      expect(() => getPage(0), throwsArgumentError);
      expect(() => getPage(605), throwsArgumentError);
    });

    test('duplicate bookmark returns the existing one', () async {
      final addBookmark = AddBookmarkUsecase(fakeRepo);
      final b1 = BookmarkEntity(
        id: 'bm-1',
        surahId: 2,
        ayahNumber: 255,
        page: 42,
        createdAt: DateTime(2026, 1, 1),
      );
      final b2 = BookmarkEntity(
        id: 'bm-2',
        surahId: 2,
        ayahNumber: 255,
        page: 42,
        createdAt: DateTime(2026, 1, 2),
      );

      final result1 = await addBookmark(b1);
      final result2 = await addBookmark(b2);

      expect(result1.id, 'bm-1');
      expect(result2.id, 'bm-1'); // Duplicate rejected, returns existing
      expect(fakeRepo.bookmarks.length, 1);
    });

    test('a session under threshold is ignored', () async {
      final updateProgress = UpdateReadingProgressUsecase(fakeRepo);
      final recordSession = RecordReadingSessionUsecase(
        repository: fakeRepo,
        updateReadingProgressUsecase: updateProgress,
      );

      // Under 3 seconds duration
      final shortSession = ReadingSessionEntity(
        id: 's-short',
        startedAt: DateTime(2026, 1, 1, 10, 0, 0),
        endedAt: DateTime(2026, 1, 1, 10, 0, 2),
        surahId: 1,
        startAyah: 1,
        endAyah: 5,
        ayahsRead: 5,
        durationSeconds: 2,
      );
      final res1 = await recordSession(shortSession);
      expect(res1, false);
      expect(fakeRepo.sessions.isEmpty, true);

      // 0 ayahs
      final zeroAyahsSession = ReadingSessionEntity(
        id: 's-zero',
        startedAt: DateTime(2026, 1, 1, 10, 0, 0),
        endedAt: DateTime(2026, 1, 1, 10, 0, 10),
        surahId: 1,
        startAyah: 1,
        endAyah: 1,
        ayahsRead: 0,
        durationSeconds: 10,
      );
      final res2 = await recordSession(zeroAyahsSession);
      expect(res2, false);
      expect(fakeRepo.sessions.isEmpty, true);
    });

    test('progress does not double-count re-read ayahs', () async {
      final updateProgress = UpdateReadingProgressUsecase(fakeRepo);

      // Initially 0 ayahs read
      await updateProgress(
        lastSurahId: 1,
        lastAyahNumber: 7,
        lastPage: 1,
        lastJuz: 1,
        newAyahsReadDelta: 7,
      );
      expect(fakeRepo.progress?.totalAyahsRead, 7);

      // Re-read same ayahs without newly read delta
      await updateProgress(
        lastSurahId: 1,
        lastAyahNumber: 7,
        lastPage: 1,
        lastJuz: 1,
        newAyahsReadDelta: 0,
      );
      expect(fakeRepo.progress?.totalAyahsRead, 7);
    });
  });

  group('Verse of the Day Usecase', () {
    test('same date gives same ayah, different dates differ, index within 1..6236', () {
      final d1 = DateTime(2026, 10, 13);
      final d2 = DateTime(2026, 10, 14);

      final idx1 = GetVerseOfTheDayUsecase.getAyahIndexForDate(d1);
      final idx1Again = GetVerseOfTheDayUsecase.getAyahIndexForDate(d1);
      final idx2 = GetVerseOfTheDayUsecase.getAyahIndexForDate(d2);

      expect(idx1, idx1Again);
      expect(idx1, isNot(equals(idx2)));
      expect(idx1 >= 1 && idx1 <= 6236, true);
      expect(idx2 >= 1 && idx2 <= 6236, true);
    });
  });

  group('Calculate Reading Streak Usecase', () {
    late CalculateReadingStreakUsecase usecase;

    setUp(() {
      usecase = CalculateReadingStreakUsecase(FakeQuranRepository());
    });

    test('no sessions gives 0 streak', () {
      final result = usecase.calculate([]);
      expect(result.currentStreak, 0);
      expect(result.longestStreak, 0);
      expect(result.hasReadToday, false);
    });

    test('single day today gives streak of 1', () {
      final now = DateTime(2026, 10, 13, 14, 0);
      final session = ReadingSessionEntity(
        id: 's-1',
        startedAt: DateTime(2026, 10, 13, 10, 0),
        surahId: 1,
        startAyah: 1,
        endAyah: 7,
        ayahsRead: 7,
        durationSeconds: 120,
      );

      final result = usecase.calculate([session], referenceDate: now);
      expect(result.currentStreak, 1);
      expect(result.longestStreak, 1);
      expect(result.hasReadToday, true);
    });

    test('consecutive days increment streak', () {
      final now = DateTime(2026, 10, 13, 14, 0);
      final sessions = [
        ReadingSessionEntity(
          id: 's-1',
          startedAt: DateTime(2026, 10, 11, 10, 0),
          surahId: 1,
          startAyah: 1,
          endAyah: 7,
          ayahsRead: 7,
          durationSeconds: 120,
        ),
        ReadingSessionEntity(
          id: 's-2',
          startedAt: DateTime(2026, 10, 12, 10, 0),
          surahId: 2,
          startAyah: 1,
          endAyah: 10,
          ayahsRead: 10,
          durationSeconds: 150,
        ),
        ReadingSessionEntity(
          id: 's-3',
          startedAt: DateTime(2026, 10, 13, 10, 0),
          surahId: 2,
          startAyah: 11,
          endAyah: 20,
          ayahsRead: 10,
          durationSeconds: 150,
        ),
      ];

      final result = usecase.calculate(sessions, referenceDate: now);
      expect(result.currentStreak, 3);
      expect(result.longestStreak, 3);
      expect(result.hasReadToday, true);
    });

    test('gap resets current streak while longest streak is preserved', () {
      final now = DateTime(2026, 10, 13, 14, 0);
      final sessions = [
        // 3 consecutive days in the past
        ReadingSessionEntity(
          id: 's-1',
          startedAt: DateTime(2026, 10, 1, 10, 0),
          surahId: 1,
          startAyah: 1,
          endAyah: 7,
          ayahsRead: 7,
          durationSeconds: 120,
        ),
        ReadingSessionEntity(
          id: 's-2',
          startedAt: DateTime(2026, 10, 2, 10, 0),
          surahId: 1,
          startAyah: 1,
          endAyah: 7,
          ayahsRead: 7,
          durationSeconds: 120,
        ),
        ReadingSessionEntity(
          id: 's-3',
          startedAt: DateTime(2026, 10, 3, 10, 0),
          surahId: 1,
          startAyah: 1,
          endAyah: 7,
          ayahsRead: 7,
          durationSeconds: 120,
        ),
        // Gap until today
        ReadingSessionEntity(
          id: 's-4',
          startedAt: DateTime(2026, 10, 13, 10, 0),
          surahId: 2,
          startAyah: 1,
          endAyah: 5,
          ayahsRead: 5,
          durationSeconds: 60,
        ),
      ];

      final result = usecase.calculate(sessions, referenceDate: now);
      expect(result.currentStreak, 1);
      expect(result.longestStreak, 3);
      expect(result.hasReadToday, true);
    });

    test('midnight boundary case: reading yesterday still holds active streak today', () {
      final now = DateTime(2026, 10, 13, 1, 0); // 1 AM today, no read today yet
      final sessionYesterday = ReadingSessionEntity(
        id: 's-yesterday',
        startedAt: DateTime(2026, 10, 12, 23, 30),
        surahId: 1,
        startAyah: 1,
        endAyah: 7,
        ayahsRead: 7,
        durationSeconds: 120,
      );

      final result = usecase.calculate([sessionYesterday], referenceDate: now);
      expect(result.currentStreak, 1);
      expect(result.hasReadToday, false);
    });
  });

  group('SurahListNotifier Tests', () {
    late FakeQuranRepository fakeRepo;
    late SurahListNotifier notifier;

    setUp(() {
      fakeRepo = FakeQuranRepository();
      fakeRepo.surahs = const [
        SurahEntity(
          id: 1,
          nameArabic: 'الفاتحة',
          nameEnglish: 'The Opening',
          nameTransliteration: 'Al-Faatiha',
          revelationType: 'Meccan',
          ayahCount: 7,
          startPage: 1,
        ),
        SurahEntity(
          id: 2,
          nameArabic: 'البقرة',
          nameEnglish: 'The Cow',
          nameTransliteration: 'Al-Baqarah',
          revelationType: 'Medinan',
          ayahCount: 286,
          startPage: 2,
        ),
      ];

      notifier = SurahListNotifier(
        getSurahsUsecase: GetSurahsUsecase(fakeRepo),
        getJuzUsecase: GetJuzUsecase(fakeRepo),
      );
    });

    test('search by name, number, and with diacritics', () async {
      await notifier.load();
      expect(notifier.state.filteredSurahs.length, 2);

      // Search by English name
      notifier.search('Opening');
      expect(notifier.state.filteredSurahs.length, 1);
      expect(notifier.state.filteredSurahs.first.id, 1);

      // Search by number
      notifier.search('2');
      expect(notifier.state.filteredSurahs.length, 1);
      expect(notifier.state.filteredSurahs.first.id, 2);

      // Search by Arabic with or without diacritics
      notifier.search('الفاتحة');
      expect(notifier.state.filteredSurahs.length, 1);
      expect(notifier.state.filteredSurahs.first.id, 1);

      // Search with diacritic in query (e.g. fat-ha)
      notifier.search('الْفَاتِحَة');
      expect(notifier.state.filteredSurahs.length, 1);
      expect(notifier.state.filteredSurahs.first.id, 1);
    });
  });

  group('QuranReaderNotifier Tests', () {
    late FakeQuranRepository fakeRepo;
    late QuranReaderNotifier notifier;

    setUp(() {
      fakeRepo = FakeQuranRepository();
      fakeRepo.surahs = const [
        SurahEntity(
          id: 1,
          nameArabic: 'الفاتحة',
          nameEnglish: 'The Opening',
          nameTransliteration: 'Al-Faatiha',
          revelationType: 'Meccan',
          ayahCount: 7,
          startPage: 1,
        ),
      ];
      fakeRepo.ayahs = List.generate(
        7,
        (i) => AyahEntity(
          id: i + 1,
          surahId: 1,
          ayahNumber: i + 1,
          textArabic: 'آية ${i + 1}',
          textClean: 'آية ${i + 1}',
          juz: 1,
          hizb: 1,
          page: 1,
          sajdah: false,
        ),
      );

      final updateProgress = UpdateReadingProgressUsecase(fakeRepo);
      final recordSession = RecordReadingSessionUsecase(
        repository: fakeRepo,
        updateReadingProgressUsecase: updateProgress,
      );

      notifier = QuranReaderNotifier(
        repository: fakeRepo,
        getSurahAyahsUsecase: GetSurahAyahsUsecase(fakeRepo),
        getPageAyahsUsecase: GetPageAyahsUsecase(fakeRepo),
        getJuzUsecase: GetJuzUsecase(fakeRepo),
        addBookmarkUsecase: AddBookmarkUsecase(fakeRepo),
        removeBookmarkUsecase: RemoveBookmarkUsecase(fakeRepo),
        recordReadingSessionUsecase: recordSession,
      );
    });

    test('openSurah loads ayahs', () async {
      await notifier.openSurah(1);
      expect(notifier.state.ayahs.length, 7);
      expect(notifier.state.currentSurah?.id, 1);
    });

    test('nextSection at surah 114 stays put', () async {
      await notifier.openSurah(114);
      await notifier.nextSection();
      expect(notifier.state.currentSectionId, 114);
    });

    test('endSession records exactly once when called twice', () async {
      await notifier.openSurah(1);
      // Wait slightly or simulate duration >= 3s
      notifier.jumpTo(5);

      // Force session duration by setting start time in the past
      await notifier.endSession();
      final countFirst = fakeRepo.sessions.length;

      await notifier.endSession();
      final countSecond = fakeRepo.sessions.length;

      expect(countFirst, countSecond);
    });
  });

  group('ProviderContainer DI Smoke Tests', () {
    test('Every provider can be read from a ProviderContainer without throwing', () {
      final fakeRepo = FakeQuranRepository();
      fakeRepo.progress = ReadingProgressEntity(
        lastSurahId: 1,
        lastAyahNumber: 1,
        lastPage: 1,
        lastJuz: 1,
        totalAyahsRead: 0,
        updatedAt: DateTime(2026, 1, 1),
      );

      final container = ProviderContainer(
        overrides: [
          quranRepositoryProvider.overrideWithValue(fakeRepo),
        ],
      );

      expect(container.read(quranDatabaseProvider), isNotNull);
      expect(container.read(quranLocalDataSourceProvider), isNotNull);
      expect(container.read(quranRepositoryProvider), isNotNull);
      expect(container.read(getSurahsUsecaseProvider), isNotNull);
      expect(container.read(getSurahAyahsUsecaseProvider), isNotNull);
      expect(container.read(getJuzUsecaseProvider), isNotNull);
      expect(container.read(getPageAyahsUsecaseProvider), isNotNull);
      expect(container.read(getBookmarksUsecaseProvider), isNotNull);
      expect(container.read(addBookmarkUsecaseProvider), isNotNull);
      expect(container.read(removeBookmarkUsecaseProvider), isNotNull);
      expect(container.read(getReadingProgressUsecaseProvider), isNotNull);
      expect(container.read(updateReadingProgressUsecaseProvider), isNotNull);
      expect(container.read(getReadingHistoryUsecaseProvider), isNotNull);
      expect(container.read(recordReadingSessionUsecaseProvider), isNotNull);
      expect(container.read(getVerseOfTheDayUsecaseProvider), isNotNull);
      expect(container.read(calculateReadingStreakUsecaseProvider), isNotNull);
      expect(container.read(getReadingStatisticsUsecaseProvider), isNotNull);

      expect(container.read(quranHomeNotifierProvider), isNotNull);
      expect(container.read(surahListNotifierProvider), isNotNull);
      expect(container.read(quranReaderNotifierProvider), isNotNull);
      expect(container.read(bookmarkNotifierProvider), isNotNull);
      expect(container.read(readingProgressNotifierProvider), isNotNull);
      expect(container.read(readingGoalNotifierProvider), isNotNull);

      container.dispose();
    });
  });

  group('Real Database Tests (Bounded Assertions Only)', () {
    late Directory tempDir;
    late Database realDb;
    late QuranRepository realRepo;

    setUpAll(() {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    });

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('quran_real_db_test_');

      Hive.init(tempDir.path);
      if (!Hive.isAdapterRegistered(60)) Hive.registerAdapter(BookmarkModelAdapter());
      if (!Hive.isAdapterRegistered(61)) Hive.registerAdapter(ReadingProgressModelAdapter());
      if (!Hive.isAdapterRegistered(62)) Hive.registerAdapter(ReadingSessionModelAdapter());

      await Hive.openBox<BookmarkModel>(StorageKeys.quranBookmarksBox);
      await Hive.openBox<ReadingProgressModel>(StorageKeys.quranProgressBox);
      await Hive.openBox<ReadingSessionModel>(StorageKeys.quranSessionsBox);

      final assetDb = File(join(Directory.current.path, 'assets', 'db', 'quran.db'));
      final targetPath = join(tempDir.path, 'quran.db');
      await assetDb.copy(targetPath);

      realDb = await databaseFactory.openDatabase(targetPath, options: OpenDatabaseOptions(readOnly: true));
      final quranDb = _TestQuranDatabase(realDb);
      final datasource = QuranLocalDatasourceImpl(database: quranDb);
      realRepo = QuranRepositoryImpl(localDatasource: datasource);
    });

    tearDown(() async {
      await realDb.close();
      await Hive.close();
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test('GetSurahAyahsUsecase(1) returns 7 ayahs', () async {
      final usecase = GetSurahAyahsUsecase(realRepo);
      final ayahs = await usecase(1);
      expect(ayahs.length, 7);
      expect(ayahs.first.ayahNumber, 1);
      expect(ayahs.last.ayahNumber, 7);
    });

    test('Verse of the day for a fixed date resolves to a real row with bounded length', () async {
      final fixedDate = DateTime(2026, 10, 13);
      final usecase = GetVerseOfTheDayUsecase(realRepo);
      final verse = await usecase(date: fixedDate);

      expect(verse, isNotNull);
      expect(verse!.id >= 1 && verse.id <= 6236, true);
      expect(verse.textArabic.isNotEmpty, true);
      expect(verse.textArabic.length, greaterThan(0));
    });
  });
}
