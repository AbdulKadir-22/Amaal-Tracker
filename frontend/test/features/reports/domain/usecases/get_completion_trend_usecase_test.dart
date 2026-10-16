import 'package:flutter_test/flutter_test.dart';
import 'package:amaal_tracker/features/reports/domain/models/daily_completion_stats.dart';
import 'package:amaal_tracker/features/reports/domain/models/ibadah_progress.dart';
import 'package:amaal_tracker/features/reports/domain/models/report_date_range.dart';
import 'package:amaal_tracker/features/reports/domain/models/report_period.dart';
import 'package:amaal_tracker/features/reports/domain/models/report_summary.dart';
import 'package:amaal_tracker/features/reports/domain/repositories/reports_repository.dart';
import 'package:amaal_tracker/features/reports/domain/usecases/get_completion_trend_usecase.dart';

class _FakeReportsRepository implements ReportsRepository {
  List<DailyCompletionStats> statsToReturn = [];

  @override
  Future<List<DailyCompletionStats>> getDailyCompletionStats(ReportDateRange range) async {
    return statsToReturn;
  }

  @override
  Future<List<IbadahProgress>> getIbadahProgress(ReportDateRange range) async {
    return [];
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
  group('GetCompletionTrendUseCase', () {
    late _FakeReportsRepository repository;
    late GetCompletionTrendUseCase useCase;

    setUp(() {
      repository = _FakeReportsRepository();
      useCase = GetCompletionTrendUseCase(repository);
    });

    test('daily report produces 7 discrete daily points ending on anchor date', () async {
      final anchor = DateTime(2026, 10, 15);
      final range = ReportDateRange.forPeriod(ReportPeriod.daily, anchor);

      // Provide sample stats for 2026-10-15 and 2026-10-14
      repository.statsToReturn = [
        DailyCompletionStats(
          date: DateTime(2026, 10, 15),
          completed: 4,
          missed: 1,
          skipped: 0,
        ),
        DailyCompletionStats(
          date: DateTime(2026, 10, 14),
          completed: 5,
          missed: 0,
          skipped: 0,
        ),
      ];

      final points = await useCase(range, today: anchor);

      expect(points.length, equals(7));
      expect(points.first.periodStart, equals(DateTime(2026, 10, 9)));
      expect(points.last.periodStart, equals(DateTime(2026, 10, 15)));

      // Day with no data produces 0% and 0 total
      final emptyDayPoint = points.first;
      expect(emptyDayPoint.percent, equals(0.0));
      expect(emptyDayPoint.completed, equals(0));
      expect(emptyDayPoint.total, equals(0));
      expect(emptyDayPoint.isCurrentBucket, isFalse);

      // Oct 15 is current bucket
      final todayPoint = points.last;
      expect(todayPoint.percent, equals(80.0));
      expect(todayPoint.completed, equals(4));
      expect(todayPoint.total, equals(5));
      expect(todayPoint.isCurrentBucket, isTrue);
    });

    test('weekly report produces 7 discrete daily points spanning Monday to Sunday', () async {
      final anchor = DateTime(2026, 10, 15); // Thursday
      final range = ReportDateRange.forPeriod(ReportPeriod.weekly, anchor);

      repository.statsToReturn = [
        DailyCompletionStats(
          date: DateTime(2026, 10, 12),
          completed: 2,
          missed: 2,
        ),
      ];

      final points = await useCase(range, today: anchor);

      expect(points.length, equals(7));
      expect(points.first.periodStart, equals(DateTime(2026, 10, 12))); // Monday
      expect(points.last.periodStart, equals(DateTime(2026, 10, 18))); // Sunday

      // Monday point has 50%
      expect(points.first.percent, equals(50.0));

      // Thursday is marked as current bucket
      final thursdayPoint = points[3];
      expect(thursdayPoint.periodStart, equals(DateTime(2026, 10, 15)));
      expect(thursdayPoint.isCurrentBucket, isTrue);
    });

    test('monthly report produces N discrete daily points matching month length', () async {
      // October: 31 days
      final anchor = DateTime(2026, 10, 15);
      final range = ReportDateRange.forPeriod(ReportPeriod.monthly, anchor);

      repository.statsToReturn = [];

      final points = await useCase(range, today: anchor);

      expect(points.length, equals(31));
      expect(points.first.periodStart, equals(DateTime(2026, 10, 1)));
      expect(points.last.periodStart, equals(DateTime(2026, 10, 31)));
      expect(points.every((p) => p.percent == 0.0), isTrue);

      final oct15Point = points[14];
      expect(oct15Point.periodStart, equals(DateTime(2026, 10, 15)));
      expect(oct15Point.isCurrentBucket, isTrue);
    });

    test('yearly report produces exactly 12 monthly points aggregating month data', () async {
      final anchor = DateTime(2026, 5, 20);
      final range = ReportDateRange.forPeriod(ReportPeriod.yearly, anchor);

      // Add stats for Jan and Feb
      repository.statsToReturn = [
        DailyCompletionStats(
          date: DateTime(2026, 1, 10),
          completed: 4,
          missed: 0,
        ),
        DailyCompletionStats(
          date: DateTime(2026, 1, 11),
          completed: 4,
          missed: 2,
        ),
        DailyCompletionStats(
          date: DateTime(2026, 2, 5),
          completed: 10,
          missed: 0,
        ),
      ];

      final points = await useCase(range, today: DateTime(2026, 5, 20));

      expect(points.length, equals(12));
      expect(points.first.periodStart, equals(DateTime(2026, 1, 1)));
      expect(points.first.periodEnd, equals(DateTime(2026, 1, 31)));
      expect(points.last.periodStart, equals(DateTime(2026, 12, 1)));
      expect(points.last.periodEnd, equals(DateTime(2026, 12, 31)));

      // Jan: completed = 8, total = 10, percent = 80.0
      expect(points[0].completed, equals(8));
      expect(points[0].total, equals(10));
      expect(points[0].percent, equals(80.0));
      expect(points[0].isCurrentBucket, isFalse);

      // May: current month
      expect(points[4].isCurrentBucket, isTrue);
      expect(points[4].percent, equals(0.0));
    });
  });
}
