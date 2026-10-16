import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:amaal_tracker/app/di/providers.dart' show
    dayRolloverProvider,
    getCompletionTrendUseCaseProvider,
    getIbadahProgressUseCaseProvider,
    getReportSummaryUseCaseProvider,
    reportsClockProvider,
    reportsLocalDataSourceProvider,
    reportsRepositoryProvider;
import 'package:amaal_tracker/core/time/day_rollover.dart';
import 'package:amaal_tracker/features/reports/data/datasources/reports_local_datasource.dart';
import 'package:amaal_tracker/features/reports/data/models/reports_aggregation_bundle.dart';
import 'package:amaal_tracker/features/reports/domain/models/daily_completion_stats.dart';
import 'package:amaal_tracker/features/reports/domain/models/ibadah_progress.dart';
import 'package:amaal_tracker/features/reports/domain/models/report_date_range.dart';
import 'package:amaal_tracker/features/reports/domain/models/report_period.dart';
import 'package:amaal_tracker/features/reports/domain/models/report_summary.dart';
import 'package:amaal_tracker/features/reports/domain/repositories/reports_repository.dart';
import 'package:amaal_tracker/features/reports/domain/usecases/get_completion_trend_usecase.dart';
import 'package:amaal_tracker/features/reports/domain/usecases/get_ibadah_progress_usecase.dart';
import 'package:amaal_tracker/features/reports/domain/usecases/get_report_summary_usecase.dart';
import 'package:amaal_tracker/features/reports/presentation/providers/report_period_provider.dart';
import 'package:amaal_tracker/features/reports/presentation/providers/reports_provider.dart';

class _FakeReportsLocalDataSource implements ReportsLocalDataSource {
  int invalidateCacheCalls = 0;

  @override
  Future<ReportsAggregationBundle> aggregateRange(ReportDateRange range) async {
    return ReportsAggregationBundle(
      range: range,
      dailyStats: [],
      summary: ReportSummary(range: range),
      ibadahProgress: [],
    );
  }

  @override
  void invalidateCache() {
    invalidateCacheCalls++;
  }
}

class _ControllableReportsRepository implements ReportsRepository {
  bool shouldThrow = false;
  Completer<ReportSummary>? slowSummaryCompleter;

  @override
  Future<ReportSummary> getReportSummary(ReportDateRange range) async {
    if (shouldThrow) throw Exception('Repository error');
    if (slowSummaryCompleter != null) {
      await slowSummaryCompleter!.future;
    }
    return ReportSummary(range: range, completed: 5, missed: 1);
  }

  @override
  Future<List<IbadahProgress>> getIbadahProgress(ReportDateRange range) async {
    if (shouldThrow) throw Exception('Repository error');
    return [
      const IbadahProgress(type: IbadahType.salah, completed: 4, target: 5, unit: IbadahUnit.prayers),
      const IbadahProgress(type: IbadahType.quran, completed: 15, target: 20, unit: IbadahUnit.pages),
      const IbadahProgress(type: IbadahType.dhikr, completed: 300, target: 500, unit: IbadahUnit.count),
      const IbadahProgress(type: IbadahType.duas, completed: 0, target: 0, unit: IbadahUnit.duas),
      const IbadahProgress(type: IbadahType.habits, completed: 2, target: 3, unit: IbadahUnit.habits),
    ];
  }

  @override
  Future<List<DailyCompletionStats>> getDailyCompletionStats(ReportDateRange range) async {
    if (shouldThrow) throw Exception('Repository error');
    return [];
  }

  @override
  Future<List<DailyCompletionStats>> getHistoricalDailyStats({
    DateTime? referenceDate,
    int days = 365,
  }) async => const [];
}


void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ReportsNotifier and reportsProvider', () {
    final fixedToday = DateTime(2026, 10, 15, 12, 0);
    late _FakeReportsLocalDataSource fakeDataSource;
    late _ControllableReportsRepository fakeRepository;

    setUp(() {
      fakeDataSource = _FakeReportsLocalDataSource();
      fakeRepository = _ControllableReportsRepository();
    });

    ProviderContainer createContainer({
      List<Override> overrides = const [],
    }) {
      return ProviderContainer(
        overrides: [
          dayRolloverProvider.overrideWith((ref) => _FixedDayRolloverNotifier(fixedToday)),
          reportsClockProvider.overrideWithValue(() => fixedToday),
          reportsEnableListenersProvider.overrideWithValue(false),
          reportsLocalDataSourceProvider.overrideWithValue(fakeDataSource),
          reportsRepositoryProvider.overrideWithValue(fakeRepository),
          getReportSummaryUseCaseProvider.overrideWith((ref) => GetReportSummaryUseCase(fakeRepository)),
          getIbadahProgressUseCaseProvider.overrideWith((ref) => GetIbadahProgressUseCase(fakeRepository)),
          getCompletionTrendUseCaseProvider.overrideWith((ref) => GetCompletionTrendUseCase(fakeRepository)),
          ...overrides,
        ],
      );
    }

    test('initial load transitions to data status with matching range', () async {
      final container = createContainer();
      addTearDown(container.dispose);

      // Listen to reportsProvider to keep it alive
      container.listen(reportsProvider, (_, _) {});

      // Wait for initial async load
      await container.read(reportsProvider.notifier).stream.firstWhere((s) => s.status != ReportsStatus.loading);

      final state = container.read(reportsProvider);
      expect(state.status, equals(ReportsStatus.data));
      expect(state.summary, isNotNull);
      expect(state.summary!.completed, equals(5));
      expect(state.ibadahProgress.length, equals(5));
      expect(state.range, equals(container.read(reportPeriodProvider).range));
      expect(state.isRefreshing, isFalse);
    });

    test('empty status when summary has no data and all progress items have no activity', () async {
      final emptyRepo = _EmptyReportsRepository();
      final container = createContainer(
        overrides: [
          reportsRepositoryProvider.overrideWithValue(emptyRepo),
          getReportSummaryUseCaseProvider.overrideWith((ref) => GetReportSummaryUseCase(emptyRepo)),
          getIbadahProgressUseCaseProvider.overrideWith((ref) => GetIbadahProgressUseCase(emptyRepo)),
          getCompletionTrendUseCaseProvider.overrideWith((ref) => GetCompletionTrendUseCase(emptyRepo)),
        ],
      );
      addTearDown(container.dispose);

      container.listen(reportsProvider, (_, _) {});
      await container.read(reportsProvider.notifier).stream.firstWhere((s) => s.status != ReportsStatus.loading);

      final state = container.read(reportsProvider);
      expect(state.status, equals(ReportsStatus.empty));
    });

    test('race-safety: slow earlier response does not overwrite faster subsequent response', () async {
      final container = createContainer();
      addTearDown(container.dispose);

      final notifier = container.read(reportsProvider.notifier);

      final range1 = ReportDateRange.forPeriod(ReportPeriod.daily, DateTime(2026, 10, 10));
      final range2 = ReportDateRange.forPeriod(ReportPeriod.daily, DateTime(2026, 10, 11));

      // Make range1 slow using completer
      fakeRepository.slowSummaryCompleter = Completer<ReportSummary>();

      // Dispatched first: range1 (slow)
      final slowCompleter = fakeRepository.slowSummaryCompleter!;
      final future1 = notifier.loadForRange(range1);

      // Dispatched second: range2 (immediate)
      fakeRepository.slowSummaryCompleter = null;
      final future2 = notifier.loadForRange(range2);

      await future2;
      expect(container.read(reportsProvider).range, equals(range2));

      // Now complete the slow range1
      // (Even if range1 completes now, its request token is stale, so it must NOT overwrite state)
      slowCompleter.complete(ReportSummary(range: range1, completed: 5, missed: 1));
      await future1;
      expect(container.read(reportsProvider).range, equals(range2));
    });

    test('error handling and retry: keeps previous data visible while error is set', () async {
      final container = createContainer();
      addTearDown(container.dispose);

      container.listen(reportsProvider, (_, _) {});
      await container.read(reportsProvider.notifier).stream.firstWhere((s) => s.status != ReportsStatus.loading);

      final initialDataState = container.read(reportsProvider);
      expect(initialDataState.status, equals(ReportsStatus.data));

      // Simulate failure on next load
      fakeRepository.shouldThrow = true;
      final nextRange = ReportDateRange.forPeriod(ReportPeriod.daily, DateTime(2026, 10, 14));
      await container.read(reportsProvider.notifier).loadForRange(nextRange);

      final errorState = container.read(reportsProvider);
      // Previous data remains visible
      expect(errorState.summary, equals(initialDataState.summary));
      expect(errorState.error, isNotNull);
      expect(errorState.isRefreshing, isFalse);

      // Retry restores when repository succeeds
      fakeRepository.shouldThrow = false;
      await container.read(reportsProvider.notifier).retry();
      expect(container.read(reportsProvider).error, isNull);
    });

    test('reactive invalidation: debounces burst of data-change signals into 1 reload and invalidates cache', () async {
      final container = createContainer();
      addTearDown(container.dispose);

      final notifier = container.read(reportsProvider.notifier);
      final currentRange = container.read(reportPeriodProvider).range;

      expect(fakeDataSource.invalidateCacheCalls, equals(0));

      // Burst of 10 rapid change signals
      for (var i = 0; i < 10; i++) {
        notifier.notifyDataChanged(currentRange);
      }

      // Wait for debounce delay
      await Future.delayed(ReportsNotifier.coalescingDelay + const Duration(milliseconds: 100));

      // Debounced into exactly one reload which called invalidateCache once
      expect(fakeDataSource.invalidateCacheCalls, equals(1));

      // Signal for past range is ignored
      final pastRange = ReportDateRange.forPeriod(ReportPeriod.daily, DateTime(2026, 10, 10));
      notifier.notifyDataChanged(pastRange);
      await Future.delayed(ReportsNotifier.coalescingDelay + const Duration(milliseconds: 100));
      expect(fakeDataSource.invalidateCacheCalls, equals(1));
    });
  });
}

class _FixedDayRolloverNotifier extends DayRolloverNotifier {
  _FixedDayRolloverNotifier(DateTime initial) : super(clock: () => initial);
}

class _EmptyReportsRepository implements ReportsRepository {
  @override
  Future<ReportSummary> getReportSummary(ReportDateRange range) async {
    return ReportSummary(range: range);
  }

  @override
  Future<List<IbadahProgress>> getIbadahProgress(ReportDateRange range) async {
    return const [
      IbadahProgress(type: IbadahType.salah, completed: 0, target: 0, unit: IbadahUnit.prayers),
      IbadahProgress(type: IbadahType.quran, completed: 0, target: 0, unit: IbadahUnit.pages),
      IbadahProgress(type: IbadahType.dhikr, completed: 0, target: 0, unit: IbadahUnit.count),
      IbadahProgress(type: IbadahType.duas, completed: 0, target: 0, unit: IbadahUnit.duas),
      IbadahProgress(type: IbadahType.habits, completed: 0, target: 0, unit: IbadahUnit.habits),
    ];
  }

  @override
  Future<List<DailyCompletionStats>> getDailyCompletionStats(ReportDateRange range) async {
    return [];
  }

  @override
  Future<List<DailyCompletionStats>> getHistoricalDailyStats({
    DateTime? referenceDate,
    int days = 365,
  }) async => const [];
}

