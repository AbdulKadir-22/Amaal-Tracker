import '../models/completion_rate_calculator.dart';
import '../models/completion_trend_point.dart';
import '../models/daily_completion_stats.dart';
import '../models/report_date_range.dart';
import '../models/report_period.dart';
import '../repositories/reports_repository.dart';

/// Use case to construct data points for the Completion Trend chart.
///
/// Business rules:
/// - Bucket rules:
///   1. [ReportPeriod.daily] & [ReportPeriod.weekly]:
///      Generates 7 discrete daily points. For weekly reports, the 7 points span
///      the week (from week start to week end). For daily reports, it spans the
///      7-day window ending on the anchor date (matching the "Last 7 Days" design).
///   2. [ReportPeriod.monthly]:
///      Generates N discrete points, one for each day of the month (from the 1st
///      to the last day).
///   3. [ReportPeriod.yearly]:
///      Generates 12 monthly discrete points (Jan through Dec of the anchor year),
///      aggregating completions and totals across each respective month.
/// - Chart days or buckets with no data produce a 0.0% point with total 0 (the chart
///   never skips points).
/// - [isCurrentBucket] is true if the bucket spans the [today] reference date.
class GetCompletionTrendUseCase {
  final ReportsRepository _repository;

  const GetCompletionTrendUseCase(this._repository);

  /// Generates the list of [CompletionTrendPoint]s for [range].
  ///
  /// Accepts an optional [today] parameter for deterministic testing of [CompletionTrendPoint.isCurrentBucket].
  Future<List<CompletionTrendPoint>> call(
    ReportDateRange range, {
    DateTime? today,
  }) async {
    final effectiveToday = _normalize(today ?? DateTime.now());

    switch (range.period) {
      case ReportPeriod.daily:
        return _buildDailyReportTrend(range, effectiveToday);

      case ReportPeriod.weekly:
        return _buildWeeklyReportTrend(range, effectiveToday);

      case ReportPeriod.monthly:
        return _buildMonthlyReportTrend(range, effectiveToday);

      case ReportPeriod.yearly:
        return _buildYearlyReportTrend(range, effectiveToday);
    }
  }

  /// 7 points ending on anchor date for daily report.
  Future<List<CompletionTrendPoint>> _buildDailyReportTrend(
    ReportDateRange range,
    DateTime today,
  ) async {
    final anchor = range.anchor;
    final start = DateTime(anchor.year, anchor.month, anchor.day - 6);
    final end = anchor;
    final trendRange = ReportDateRange(
      period: ReportPeriod.daily,
      start: start,
      end: end,
      anchor: anchor,
    );

    return _buildDailyBucketPoints(trendRange, today);
  }

  /// 7 points corresponding to Monday-to-Sunday of the weekly report.
  Future<List<CompletionTrendPoint>> _buildWeeklyReportTrend(
    ReportDateRange range,
    DateTime today,
  ) async {
    return _buildDailyBucketPoints(range, today);
  }

  /// One point per calendar day of the month.
  Future<List<CompletionTrendPoint>> _buildMonthlyReportTrend(
    ReportDateRange range,
    DateTime today,
  ) async {
    return _buildDailyBucketPoints(range, today);
  }

  /// Helper to map day-by-day stats into 1-day bucket trend points.
  Future<List<CompletionTrendPoint>> _buildDailyBucketPoints(
    ReportDateRange range,
    DateTime today,
  ) async {
    final statsList = await _repository.getDailyCompletionStats(range);
    final statsMap = <String, DailyCompletionStats>{};
    for (final s in statsList) {
      statsMap[_dateKey(s.date)] = s;
    }

    final points = <CompletionTrendPoint>[];
    for (final date in range.days) {
      final key = _dateKey(date);
      final stats = statsMap[key] ?? DailyCompletionStats.empty(date);

      final isCurrent = date.year == today.year &&
          date.month == today.month &&
          date.day == today.day;

      points.add(
        CompletionTrendPoint(
          periodStart: date,
          periodEnd: date,
          percent: stats.completionPercent,
          completed: stats.completed,
          total: stats.countedTotal,
          isCurrentBucket: isCurrent,
        ),
      );
    }

    return points;
  }

  /// 12 points, one per calendar month of anchor's year.
  Future<List<CompletionTrendPoint>> _buildYearlyReportTrend(
    ReportDateRange range,
    DateTime today,
  ) async {
    final year = range.anchor.year;
    final yearRange = ReportDateRange(
      period: ReportPeriod.yearly,
      start: DateTime(year, 1, 1),
      end: DateTime(year, 12, 31),
      anchor: range.anchor,
    );

    final statsList = await _repository.getDailyCompletionStats(yearRange);

    // Group stats by month (1..12)
    final statsByMonth = <int, List<DailyCompletionStats>>{};
    for (var m = 1; m <= 12; m++) {
      statsByMonth[m] = [];
    }
    for (final s in statsList) {
      if (s.date.year == year) {
        statsByMonth[s.date.month]?.add(s);
      }
    }

    final points = <CompletionTrendPoint>[];
    for (var m = 1; m <= 12; m++) {
      final monthStart = DateTime(year, m, 1);
      final monthEnd = DateTime(year, m + 1, 0); // last day of month

      final monthStats = statsByMonth[m] ?? [];
      var completedSum = 0;
      var missedSum = 0;
      var skippedSum = 0;
      var pendingSum = 0;

      for (final s in monthStats) {
        completedSum += s.completed;
        missedSum += s.missed;
        skippedSum += s.skipped;
        pendingSum += s.pending;
      }

      final totalSum = completedSum + missedSum + skippedSum + pendingSum;
      final countedTotal = totalSum - skippedSum;

      final percent = CompletionRateCalculator.calculatePercent(
        completed: completedSum,
        total: totalSum,
        skipped: skippedSum,
      );

      final isCurrentMonth = today.year == year && today.month == m;

      points.add(
        CompletionTrendPoint(
          periodStart: monthStart,
          periodEnd: monthEnd,
          percent: percent,
          completed: completedSum,
          total: countedTotal,
          isCurrentBucket: isCurrentMonth,
        ),
      );
    }

    return points;
  }

  static DateTime _normalize(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

  static String _dateKey(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }
}
