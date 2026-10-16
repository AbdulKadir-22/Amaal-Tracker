import 'package:flutter_test/flutter_test.dart';
import 'package:amaal_tracker/features/reports/domain/models/daily_completion_stats.dart';
import 'package:amaal_tracker/features/reports/domain/models/ibadah_progress.dart';
import 'package:amaal_tracker/features/reports/domain/models/report_date_range.dart';
import 'package:amaal_tracker/features/reports/domain/models/report_period.dart';
import 'package:amaal_tracker/features/reports/domain/models/report_summary.dart';
import 'package:amaal_tracker/features/reports/domain/repositories/reports_repository.dart';
import 'package:amaal_tracker/features/reports/domain/usecases/get_daily_completion_stats_usecase.dart';
import 'package:amaal_tracker/features/reports/domain/usecases/get_report_date_range_usecase.dart';
import 'package:amaal_tracker/features/reports/domain/usecases/get_report_summary_usecase.dart';

class _FakeReportsRepository implements ReportsRepository {
  ReportSummary? summaryToReturn;
  List<DailyCompletionStats> statsToReturn = [];

  @override
  Future<ReportSummary> getReportSummary(ReportDateRange range) async {
    return summaryToReturn ?? ReportSummary(range: range);
  }

  @override
  Future<List<DailyCompletionStats>> getDailyCompletionStats(ReportDateRange range) async {
    return statsToReturn;
  }

  @override
  Future<List<IbadahProgress>> getIbadahProgress(ReportDateRange range) async {
    return [];
  }

  @override
  Future<List<DailyCompletionStats>> getHistoricalDailyStats({
    DateTime? referenceDate,
    int days = 365,
  }) async => const [];
}


void main() {
  group('GetReportDateRangeUseCase', () {
    const useCase = GetReportDateRangeUseCase();

    test('creates date range correctly and respects next() boundaries', () {
      final today = DateTime(2026, 10, 15);
      final range = useCase(ReportPeriod.daily, today);

      expect(range.start, equals(DateTime(2026, 10, 15)));

      // Next into future returns null
      final nextRange = useCase.next(range, today: today);
      expect(nextRange, isNull);

      // Previous returns yesterday
      final prevRange = useCase.previous(range);
      expect(prevRange.start, equals(DateTime(2026, 10, 14)));

      // Next from yesterday returns today
      final restoredToday = useCase.next(prevRange, today: today);
      expect(restoredToday, equals(range));
    });
  });

  group('GetReportSummaryUseCase', () {
    test('forwards query to repository', () async {
      final repo = _FakeReportsRepository();
      final useCase = GetReportSummaryUseCase(repo);
      final range = ReportDateRange.forPeriod(ReportPeriod.daily, DateTime(2026, 10, 15));
      repo.summaryToReturn = ReportSummary(range: range, completed: 4, missed: 1);

      final result = await useCase(range);
      expect(result.completed, equals(4));
      expect(result.missed, equals(1));
    });
  });

  group('GetDailyCompletionStatsUseCase', () {
    test('sorts ascending and fills missing dates with empty stats', () async {
      final repo = _FakeReportsRepository();
      final useCase = GetDailyCompletionStatsUseCase(repo);
      final range = ReportDateRange(
        period: ReportPeriod.daily,
        start: DateTime(2026, 10, 10),
        end: DateTime(2026, 10, 12),
        anchor: DateTime(2026, 10, 12),
      );

      // Provide stats only for Oct 12 and Oct 10 out of order
      repo.statsToReturn = [
        DailyCompletionStats(date: DateTime(2026, 10, 12), completed: 5),
        DailyCompletionStats(date: DateTime(2026, 10, 10), completed: 3),
      ];

      final results = await useCase(range);

      expect(results.length, equals(3));
      expect(results[0].date, equals(DateTime(2026, 10, 10)));
      expect(results[0].completed, equals(3));

      // Oct 11 was filled with empty stats
      expect(results[1].date, equals(DateTime(2026, 10, 11)));
      expect(results[1].completed, equals(0));
      expect(results[1].hasData, isFalse);

      expect(results[2].date, equals(DateTime(2026, 10, 12)));
      expect(results[2].completed, equals(5));
    });
  });
}
