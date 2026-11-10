import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:amaal_tracker/core/storage/preference_service.dart';
import 'package:amaal_tracker/features/quran/domain/entities/ayah_entity.dart';
import 'package:amaal_tracker/features/quran/domain/entities/surah_entity.dart';
import 'package:amaal_tracker/features/quran/domain/usecases/add_bookmark_usecase.dart';
import 'package:amaal_tracker/features/quran/domain/usecases/get_juz_usecase.dart';
import 'package:amaal_tracker/features/quran/domain/usecases/get_page_ayahs_usecase.dart';
import 'package:amaal_tracker/features/quran/domain/usecases/get_surah_ayahs_usecase.dart';
import 'package:amaal_tracker/features/quran/domain/usecases/record_reading_session_usecase.dart';
import 'package:amaal_tracker/features/quran/domain/usecases/remove_bookmark_usecase.dart';
import 'package:amaal_tracker/features/quran/domain/usecases/update_reading_progress_usecase.dart';
import 'package:amaal_tracker/features/quran/presentation/providers/quran_reader_provider.dart';

import 'fake_quran_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SharedFakeQuranRepository fakeRepo;
  late QuranReaderNotifier notifier;
  late PreferenceService preferenceService;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    preferenceService = PreferenceService(prefs);

    fakeRepo = SharedFakeQuranRepository();
    fakeRepo.surahs = const [
      SurahEntity(
        id: 1,
        nameArabic: 'الفاتحة',
        nameEnglish: 'The Opening',
        nameTransliteration: 'Al-Fatiha',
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

    fakeRepo.ayahs = [
      ...List.generate(
        7,
        (i) => AyahEntity(
          id: i + 1,
          surahId: 1,
          ayahNumber: i + 1,
          textArabic: 'آية ${i + 1}',
          textClean: 'اية ${i + 1}',
          juz: 1,
          hizb: 1,
          page: 1,
          sajdah: false,
        ),
      ),
      ...List.generate(
        10,
        (i) => AyahEntity(
          id: 7 + i + 1,
          surahId: 2,
          ayahNumber: i + 1,
          textArabic: 'آية بقرة ${i + 1}',
          textClean: 'اية بقرة ${i + 1}',
          juz: 1,
          hizb: 1,
          page: 2,
          sajdah: false,
        ),
      ),
    ];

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
      preferenceService: preferenceService,
    );
  });

  group('QuranReaderNotifier - View Mode & Position Preservation', () {
    // MUSHAF-DISABLED: Test commented out while Mushaf mode is disabled
    /*
    test('setViewMode preserves position from ayahList to mushafPage and back', () async {
      await notifier.openSurah(1, initialAyah: 4);
      expect(notifier.state.currentAyahNumber, 4);
      expect(notifier.state.currentPage, 1);
      expect(notifier.state.viewMode, ReaderViewMode.ayahList);

      // Switch to mushafPage
      await notifier.setViewMode(ReaderViewMode.mushafPage);
      expect(notifier.state.viewMode, ReaderViewMode.mushafPage);
      expect(notifier.state.currentPageNumber, 1);

      // In mushafPage, user navigates to page 2
      notifier.onPageChanged(2, firstAyah: fakeRepo.ayahs[7]);
      expect(notifier.state.currentPageNumber, 2);

      // Switch back to ayahList
      await notifier.setViewMode(ReaderViewMode.ayahList);
      expect(notifier.state.viewMode, ReaderViewMode.ayahList);
      // The surah switched to Surah 2, ayah 1
      expect(notifier.state.currentSectionId, 2);
      expect(notifier.state.currentAyahNumber, 1);
    });
    */

    test('settings persist and reload correctly', () async {
      notifier.setFontSize(32.0);
      notifier.setShowTranslation(false);
      // MUSHAF-DISABLED: mushafPage mode persists as ignored
      // await notifier.setViewMode(ReaderViewMode.mushafPage);

      expect(notifier.state.settings.arabicFontSize, 32.0);
      expect(notifier.state.settings.showTranslation, false);
      expect(notifier.state.settings.viewMode, ReaderViewMode.ayahList);

      // Re-instantiate notifier with same preferenceService
      final newNotifier = QuranReaderNotifier(
        repository: fakeRepo,
        getSurahAyahsUsecase: GetSurahAyahsUsecase(fakeRepo),
        getPageAyahsUsecase: GetPageAyahsUsecase(fakeRepo),
        getJuzUsecase: GetJuzUsecase(fakeRepo),
        addBookmarkUsecase: AddBookmarkUsecase(fakeRepo),
        removeBookmarkUsecase: RemoveBookmarkUsecase(fakeRepo),
        recordReadingSessionUsecase: RecordReadingSessionUsecase(
          repository: fakeRepo,
          updateReadingProgressUsecase: UpdateReadingProgressUsecase(fakeRepo),
        ),
        preferenceService: preferenceService,
      );

      expect(newNotifier.state.settings.arabicFontSize, 32.0);
      expect(newNotifier.state.settings.showTranslation, false);
      expect(newNotifier.state.viewMode, ReaderViewMode.ayahList);
    });
  });

  group('QuranReaderNotifier - Scope Bounds', () {
    test('surah scope bounds check (1 to 114)', () async {
      await notifier.openSurah(1);
      await notifier.previousSection();
      expect(notifier.state.currentSectionId, 1); // Stays at 1

      // Set to 114
      notifier.state = notifier.state.copyWith(currentSectionId: 114);
      await notifier.nextSection();
      expect(notifier.state.currentSectionId, 114); // Stays at 114
    });

    test('page scope bounds check (1 to 604)', () async {
      await notifier.openPage(1);
      await notifier.previousSection();
      expect(notifier.state.currentSectionId, 1); // Stays at 1

      notifier.state = notifier.state.copyWith(currentSectionId: 604);
      await notifier.nextSection();
      expect(notifier.state.currentSectionId, 604); // Stays at 604
    });

    test('juz scope bounds check (1 to 30)', () async {
      await notifier.openJuz(1);
      await notifier.previousSection();
      expect(notifier.state.currentSectionId, 1); // Stays at 1

      notifier.state = notifier.state.copyWith(currentSectionId: 30);
      await notifier.nextSection();
      expect(notifier.state.currentSectionId, 30); // Stays at 30
    });
  });

  group('QuranReaderNotifier - Session Lifecycle', () {
    test('endSession called twice records once / idempotence', () async {
      await notifier.openSurah(1);
      notifier.jumpTo(5);

      await notifier.endSession();
      final countFirst = fakeRepo.sessions.length;

      // Second call does not record again
      await notifier.endSession();
      final countSecond = fakeRepo.sessions.length;
      expect(countFirst, countSecond);
    });
  });
}
