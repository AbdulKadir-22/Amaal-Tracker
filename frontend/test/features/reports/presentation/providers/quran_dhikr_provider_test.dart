import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:amaal_tracker/features/reports/domain/models/dhikr_progress_summary.dart';
import 'package:amaal_tracker/features/reports/domain/models/quran_progress_summary.dart';
import 'package:amaal_tracker/features/reports/domain/models/report_period.dart';
import 'package:amaal_tracker/features/reports/domain/repositories/quran_dhikr_report_repository.dart';
import 'package:amaal_tracker/features/reports/domain/usecases/get_dhikr_progress_summary_usecase.dart';
import 'package:amaal_tracker/features/reports/domain/usecases/get_quran_progress_summary_usecase.dart';
import 'package:amaal_tracker/features/reports/presentation/providers/quran_dhikr_provider.dart';

class _MockQuranDhikrRepository implements QuranDhikrReportRepository {
  int quranCalls = 0;
  int dhikrCalls = 0;
  Completer<QuranProgressSummary>? quranCompleter;

  @override
  Future<QuranProgressSummary> getQuranSummary({
    required ReportPeriod period,
    DateTime? referenceDate,
  }) async {
    quranCalls++;
    if (quranCompleter != null) {
      return quranCompleter!.future;
    }
    return QuranProgressSummary(
      pagesRead: period == ReportPeriod.yearly ? 500 : 120,
      pageTarget: 200,
      pagesToday: 5,
      currentStreak: 8,
      juzCompleted: 2,
    );
  }

  @override
  Future<DhikrProgressSummary> getDhikrSummary({
    required ReportPeriod period,
    DateTime? referenceDate,
  }) async {
    dhikrCalls++;
    return DhikrProgressSummary(
      countInPeriod: period == ReportPeriod.monthly ? 3000 : 720,
      countTarget: 1000,
      todayCount: 200,
      currentStreak: 12,
      totalCount: 5320,
    );
  }
}

void main() {
  late _MockQuranDhikrRepository mockRepo;
  late GetQuranProgressSummaryUseCase getQuranSummaryUseCase;
  late GetDhikrProgressSummaryUseCase getDhikrSummaryUseCase;

  setUp(() {
    mockRepo = _MockQuranDhikrRepository();
    getQuranSummaryUseCase = GetQuranProgressSummaryUseCase(mockRepo);
    getDhikrSummaryUseCase = GetDhikrProgressSummaryUseCase(mockRepo);
  });

  group('QuranDhikrNotifier Tests', () {
    test('initializes with Quran mode and loads both summaries', () async {
      final notifier = QuranDhikrNotifier(
        getQuranSummaryUseCase: getQuranSummaryUseCase,
        getDhikrSummaryUseCase: getDhikrSummaryUseCase,
      );

      // Await initial load
      await Future.delayed(const Duration(milliseconds: 10));

      expect(notifier.state.mode, QuranDhikrMode.quran);
      expect(notifier.state.status, QuranDhikrStatus.data);
      expect(notifier.state.quranSummary?.pagesRead, 120);
      expect(notifier.state.dhikrSummary?.countInPeriod, 720);
      expect(mockRepo.quranCalls, 1);
      expect(mockRepo.dhikrCalls, 1);
    });

    test('toggling mode changes active dashboard', () async {
      final notifier = QuranDhikrNotifier(
        getQuranSummaryUseCase: getQuranSummaryUseCase,
        getDhikrSummaryUseCase: getDhikrSummaryUseCase,
      );
      await Future.delayed(const Duration(milliseconds: 10));

      notifier.setMode(QuranDhikrMode.dhikr);
      expect(notifier.state.mode, QuranDhikrMode.dhikr);

      notifier.setMode(QuranDhikrMode.quran);
      expect(notifier.state.mode, QuranDhikrMode.quran);
    });

    test('sub-period change reloads only the affected card', () async {
      final notifier = QuranDhikrNotifier(
        getQuranSummaryUseCase: getQuranSummaryUseCase,
        getDhikrSummaryUseCase: getDhikrSummaryUseCase,
      );
      await Future.delayed(const Duration(milliseconds: 10));

      expect(mockRepo.quranCalls, 1);
      expect(mockRepo.dhikrCalls, 1);

      // Change Quran sub-period to yearly
      await notifier.setQuranPeriod(QuranSubPeriod.thisYear);

      // Only Quran was called again!
      expect(mockRepo.quranCalls, 2);
      expect(mockRepo.dhikrCalls, 1);
      expect(notifier.state.quranSummary?.pagesRead, 500);

      // Change Dhikr sub-period to monthly
      await notifier.setDhikrPeriod(DhikrSubPeriod.thisMonth);

      // Only Dhikr was called again!
      expect(mockRepo.quranCalls, 2);
      expect(mockRepo.dhikrCalls, 2);
      expect(notifier.state.dhikrSummary?.countInPeriod, 3000);
    });

    test('race-safety: slow request does not overwrite faster subsequent request', () async {
      final slowCompleter = Completer<QuranProgressSummary>();
      mockRepo.quranCompleter = slowCompleter;

      final notifier = QuranDhikrNotifier(
        getQuranSummaryUseCase: getQuranSummaryUseCase,
        getDhikrSummaryUseCase: getDhikrSummaryUseCase,
      );

      // Slow request is in flight
      final firstLoad = notifier.setQuranPeriod(QuranSubPeriod.thisWeek);

      // Now dispatch faster request
      mockRepo.quranCompleter = null; // Next call resolves instantly
      final secondLoad = notifier.setQuranPeriod(QuranSubPeriod.thisYear);
      await secondLoad;

      expect(notifier.state.quranPeriod, QuranSubPeriod.thisYear);
      expect(notifier.state.quranSummary?.pagesRead, 500);

      // Now let the slow first request finish
      slowCompleter.complete(
        const QuranProgressSummary(
          pagesRead: 99,
          pageTarget: 100,
          pagesToday: 1,
          currentStreak: 1,
          juzCompleted: 1,
        ),
      );
      await firstLoad;

      // Newer response was NOT overwritten by older response!
      expect(notifier.state.quranPeriod, QuranSubPeriod.thisYear);
      expect(notifier.state.quranSummary?.pagesRead, 500);
    });

    test('debounced data-change signal triggers coalesced reload', () async {
      final notifier = QuranDhikrNotifier(
        getQuranSummaryUseCase: getQuranSummaryUseCase,
        getDhikrSummaryUseCase: getDhikrSummaryUseCase,
      );
      await Future.delayed(const Duration(milliseconds: 10));

      expect(mockRepo.quranCalls, 1);

      // Rapidly fire multiple change signals
      notifier.notifyDataChanged();
      notifier.notifyDataChanged();
      notifier.notifyDataChanged();

      // Within coalescing delay, no extra call yet
      await Future.delayed(const Duration(milliseconds: 100));
      expect(mockRepo.quranCalls, 1);

      // After coalescing delay (350ms), exactly 1 combined call occurred!
      await Future.delayed(const Duration(milliseconds: 300));
      expect(mockRepo.quranCalls, 2);
      expect(mockRepo.dhikrCalls, 2);
    });
  });
}
