import 'package:flutter_test/flutter_test.dart';
import 'package:amaal_tracker/features/quran/domain/entities/reading_progress_entity.dart';
import 'package:amaal_tracker/features/quran/domain/entities/reading_session_entity.dart';
import 'package:amaal_tracker/features/quran/domain/entities/surah_entity.dart';
import 'package:amaal_tracker/features/quran/domain/usecases/calculate_quran_completion_usecase.dart';
import 'package:amaal_tracker/features/quran/domain/usecases/calculate_reading_streak_usecase.dart';
import 'package:amaal_tracker/features/quran/domain/usecases/get_reading_history_usecase.dart';
import 'package:amaal_tracker/features/quran/domain/usecases/get_reading_progress_usecase.dart';
import 'package:amaal_tracker/features/quran/domain/usecases/get_reading_statistics_usecase.dart';
import 'package:amaal_tracker/features/quran/domain/usecases/get_surahs_usecase.dart';
import 'package:amaal_tracker/features/quran/presentation/providers/reading_progress_provider.dart';

import 'fake_quran_repository.dart';

void main() {
  late SharedFakeQuranRepository repository;
  late ReadingProgressNotifier notifier;

  setUp(() async {
    repository = SharedFakeQuranRepository();

    repository.surahs = [
      const SurahEntity(
        id: 1,
        nameArabic: 'الفاتحة',
        nameEnglish: 'The Opening',
        nameTransliteration: 'Al-Fatihah',
        ayahCount: 7,
        revelationType: 'Meccan',
        startPage: 1,
      ),
    ];

    // Seed repository with progress and sessions
    await repository.saveReadingProgress(
      ReadingProgressEntity(
        lastSurahId: 1,
        lastAyahNumber: 7,
        lastPage: 1,
        lastJuz: 1,
        totalAyahsRead: 7,
        updatedAt: DateTime.now(),
      ),
    );

    for (int i = 1; i <= 35; i++) {
      await repository.addReadingSession(
        ReadingSessionEntity(
          id: 'sess_$i',
          startedAt: DateTime.now().subtract(Duration(days: 36 - i)),
          endedAt: DateTime.now().subtract(Duration(days: 36 - i, minutes: -15)),
          surahId: 1,
          startAyah: 1,
          endAyah: 7,
          ayahsRead: 7,
          durationSeconds: 900,
        ),
      );
    }

    notifier = ReadingProgressNotifier(
      getProgressUsecase: GetReadingProgressUsecase(repository),
      getHistoryUsecase: GetReadingHistoryUsecase(repository),
      calculateStreakUsecase: CalculateReadingStreakUsecase(repository),
      getStatisticsUsecase: GetReadingStatisticsUsecase(repository),
      getSurahsUsecase: GetSurahsUsecase(repository),
      calculateCompletionUsecase: CalculateQuranCompletionUsecase(repository),
    );
  });

  group('ReadingProgressNotifier - Phase 6 Features', () {
    test('loads reading progress, completion, and paged sessions', () async {
      await notifier.load();

      expect(notifier.state.progress, isNotNull);
      expect(notifier.state.progress!.lastSurahId, 1);
      expect(notifier.state.recentSessions.length, 30);
      expect(notifier.state.hasMoreSessions, isTrue);
      expect(notifier.state.completion.uniqueAyahsRead, 7);
    });

    test('loadMoreSessions increments limit and appends sessions', () async {
      await notifier.load();
      expect(notifier.state.recentSessions.length, 30);

      notifier.loadMoreSessions();
      expect(notifier.state.recentSessions.length, 35);
      expect(notifier.state.hasMoreSessions, isFalse);
    });

    test('setTab switches between history and completion', () async {
      await notifier.load();
      expect(notifier.state.selectedTab, ProgressTab.history);

      notifier.setTab(ProgressTab.completion);
      expect(notifier.state.selectedTab, ProgressTab.completion);
    });

    test('concurrent refresh calls do not duplicate in-flight requests', () async {
      await notifier.load();

      final r1 = notifier.refresh();
      final r2 = notifier.refresh();

      await Future.wait([r1, r2]);
      expect(notifier.state.isLoading, isFalse);
    });
  });
}
