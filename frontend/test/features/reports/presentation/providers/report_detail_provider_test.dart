import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:amaal_tracker/app/di/providers.dart' show
    dayRolloverProvider,
    getDailyCompletionStatsUseCaseProvider,
    getIbadahProgressUseCaseProvider,
    reportsClockProvider,
    reportsRepositoryProvider;
import 'package:amaal_tracker/core/time/day_rollover.dart';
import 'package:amaal_tracker/features/reports/domain/models/daily_completion_stats.dart';
import 'package:amaal_tracker/features/reports/domain/models/ibadah_progress.dart';
import 'package:amaal_tracker/features/reports/domain/models/report_date_range.dart';
import 'package:amaal_tracker/features/reports/domain/models/report_period.dart';
import 'package:amaal_tracker/features/reports/domain/models/report_summary.dart';
import 'package:amaal_tracker/features/reports/domain/repositories/reports_repository.dart';
import 'package:amaal_tracker/features/reports/domain/usecases/get_daily_completion_stats_usecase.dart';
import 'package:amaal_tracker/features/reports/domain/usecases/get_ibadah_progress_usecase.dart';
import 'package:amaal_tracker/features/reports/presentation/providers/report_detail_provider.dart';
import 'package:amaal_tracker/features/reports/presentation/providers/report_period_provider.dart';

class _FakeReportsRepository implements ReportsRepository {
  @override
  Future<List<DailyCompletionStats>> getDailyCompletionStats(ReportDateRange range) async {
    return [
      DailyCompletionStats(
        date: DateTime(2026, 10, 15),
        completed: 4,
        missed: 1,
        byType: {
          IbadahType.salah: const IbadahProgress(
            type: IbadahType.salah,
            completed: 4,
            target: 5,
            unit: IbadahUnit.prayers,
          ),
          IbadahType.quran: const IbadahProgress(
            type: IbadahType.quran,
            completed: 12,
            target: 20,
            unit: IbadahUnit.pages,
          ),
          IbadahType.dhikr: const IbadahProgress(
            type: IbadahType.dhikr,
            completed: 300,
            target: 500,
            unit: IbadahUnit.count,
          ),
          IbadahType.duas: const IbadahProgress(
            type: IbadahType.duas,
            completed: 0,
            target: 0,
            unit: IbadahUnit.duas,
          ),
          IbadahType.habits: const IbadahProgress(
            type: IbadahType.habits,
            completed: 2,
            target: 3,
            unit: IbadahUnit.habits,
          ),
        },
      ),
    ];
  }

  @override
  Future<List<IbadahProgress>> getIbadahProgress(ReportDateRange range) async {
    return const [
      IbadahProgress(type: IbadahType.salah, completed: 4, target: 5, unit: IbadahUnit.prayers),
      IbadahProgress(type: IbadahType.quran, completed: 12, target: 20, unit: IbadahUnit.pages),
      IbadahProgress(type: IbadahType.dhikr, completed: 300, target: 500, unit: IbadahUnit.count),
      IbadahProgress(type: IbadahType.duas, completed: 0, target: 0, unit: IbadahUnit.duas),
      IbadahProgress(type: IbadahType.habits, completed: 2, target: 3, unit: IbadahUnit.habits),
    ];
  }

  @override
  Future<ReportSummary> getReportSummary(ReportDateRange range) async {
    return ReportSummary(range: range);
  }

  @override
  Future<List<DailyCompletionStats>> getHistoricalDailyStats({
    DateTime? referenceDate,
    int days = 365,
  }) async => const [];
}


void main() {
  group('ReportDetailNotifier and reportDetailProvider', () {
    final fixedToday = DateTime(2026, 10, 15, 12, 0);
    late _FakeReportsRepository fakeRepo;

    setUp(() {
      fakeRepo = _FakeReportsRepository();
    });

    ProviderContainer createContainer() {
      return ProviderContainer(
        overrides: [
          dayRolloverProvider.overrideWith((ref) => _FixedDayRolloverNotifier(fixedToday)),
          reportsClockProvider.overrideWithValue(() => fixedToday),
          reportsRepositoryProvider.overrideWithValue(fakeRepo),
          getDailyCompletionStatsUseCaseProvider.overrideWith((ref) => GetDailyCompletionStatsUseCase(fakeRepo)),
          getIbadahProgressUseCaseProvider.overrideWith((ref) => GetIbadahProgressUseCase(fakeRepo)),
        ],
      );
    }

    test('synchronizes with shared period state and loads per-type data', () async {
      final container = createContainer();
      addTearDown(container.dispose);

      // Listen to Salah detail provider
      container.listen(reportDetailProvider(IbadahType.salah), (_, _) {});
      await container.read(reportDetailProvider(IbadahType.salah).notifier).stream.firstWhere((s) => s.status != ReportDetailStatus.loading);

      final state = container.read(reportDetailProvider(IbadahType.salah));
      expect(state.status, equals(ReportDetailStatus.data));
      expect(state.type, equals(IbadahType.salah));
      expect(state.progress?.completed, equals(4));
      expect(state.progress?.target, equals(5));
      expect(state.series.length, equals(1));
      expect(state.series.first.completed, equals(4));

      // Change period in shared controller
      container.read(reportPeriodProvider.notifier).setPeriod(ReportPeriod.weekly);
      await container.read(reportDetailProvider(IbadahType.salah).notifier).stream.firstWhere((s) => s.status != ReportDetailStatus.loading);

      // Detail state range updated automatically
      expect(container.read(reportDetailProvider(IbadahType.salah)).range?.period, equals(ReportPeriod.weekly));
    });

    test('Duas with 0 completed and 0 target yields empty status', () async {
      final container = createContainer();
      addTearDown(container.dispose);

      container.listen(reportDetailProvider(IbadahType.duas), (_, _) {});
      await container.read(reportDetailProvider(IbadahType.duas).notifier).stream.firstWhere((s) => s.status != ReportDetailStatus.loading);

      final state = container.read(reportDetailProvider(IbadahType.duas));
      expect(state.status, equals(ReportDetailStatus.empty));
      expect(state.progress?.completed, equals(0));
      expect(state.progress?.target, equals(0));
    });
  });
}

class _FixedDayRolloverNotifier extends DayRolloverNotifier {
  _FixedDayRolloverNotifier(DateTime initial) : super(clock: () => initial);
}
