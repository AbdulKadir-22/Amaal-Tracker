import 'dart:math' as math;

import '../../../../app/localization/app_strings_localized.dart';
import '../../domain/models/completion_trend_point.dart';
import '../../domain/models/ibadah_progress.dart';
import '../../domain/models/report_period.dart';
import '../providers/report_detail_provider.dart';
import 'report_formatters.dart';

/// Pure calculation and display derivations for Report Detail presentation.
///
/// Ensures zero business/aggregation logic in UI widgets and guarantees safe divisions.
abstract class ReportDetailFormatters {
  /// Computes the sum of completed counts across [series].
  static int totalCompleted(List<IbadahDailyPoint> series) {
    return series.fold<int>(0, (sum, p) => sum + p.completed);
  }

  /// Computes the sum of target counts across [series].
  static int totalTarget(List<IbadahDailyPoint> series) {
    return series.fold<int>(0, (sum, p) => sum + p.target);
  }

  /// Computes the sum of missed units across [series].
  ///
  /// For each day, missed units are `max(0, target - completed)`.
  static int totalMissed(List<IbadahDailyPoint> series) {
    return series.fold<int>(0, (sum, p) {
      if (p.target <= 0) return sum;
      final rem = p.target - p.completed;
      return sum + (rem > 0 ? rem : 0);
    });
  }

  /// Returns the count of days where [completed] > 0.
  static int daysWithActivity(List<IbadahDailyPoint> series) {
    return series.where((p) => p.completed > 0).length;
  }

  /// Returns the count of days where target was met or exceeded ([target] > 0 and [completed] >= [target]).
  static int daysGoalMet(List<IbadahDailyPoint> series) {
    return series.where((p) => p.target > 0 && p.completed >= p.target).length;
  }

  /// Returns the maximum [completed] count on any single day in [series].
  static int bestDayCount(List<IbadahDailyPoint> series) {
    if (series.isEmpty) return 0;
    return series.map((p) => p.completed).fold<int>(0, math.max);
  }

  /// Returns the average completed count per active day ([completed] > 0).
  ///
  /// Safe division: returns `0.0` when there are no active days.
  static double averagePerActiveDay(List<IbadahDailyPoint> series) {
    final active = daysWithActivity(series);
    if (active == 0) return 0.0;
    return totalCompleted(series) / active;
  }

  /// Returns the average completed count per day across all days in [series].
  ///
  /// Safe division: returns `0.0` when [series] is empty.
  static double dailyAverage(List<IbadahDailyPoint> series) {
    if (series.isEmpty) return 0.0;
    return totalCompleted(series) / series.length;
  }

  /// Returns the count of "perfect" days (where all target items were fulfilled).
  static int perfectDays(List<IbadahDailyPoint> series) {
    return daysGoalMet(series);
  }

  /// Resolves the localized category report screen title (e.g. "Salah Report").
  static String resolveCategoryTitle(IbadahType type, LocalizedStrings strings) {
    switch (type) {
      case IbadahType.salah:
        return '${strings.ibadahSalah} ${strings.reportsTitle}';
      case IbadahType.quran:
        return '${strings.ibadahQuran} ${strings.reportsTitle}';
      case IbadahType.dhikr:
        return '${strings.ibadahDhikr} ${strings.reportsTitle}';
      case IbadahType.duas:
        return '${strings.ibadahDuas} ${strings.reportsTitle}';
      case IbadahType.habits:
        return '${strings.ibadahHabits} ${strings.reportsTitle}';
    }
  }

  /// Resolves the period summary card title adapting to active [period].
  static String resolvePeriodSummaryTitle(
    IbadahType type,
    ReportPeriod period,
    LocalizedStrings strings,
  ) {
    switch (period) {
      case ReportPeriod.daily:
        return strings.todayProgress;
      case ReportPeriod.weekly:
        return strings.thisWeekProgress;
      case ReportPeriod.monthly:
        return strings.thisMonthProgress;
      case ReportPeriod.yearly:
        return strings.thisYearProgress;
    }
  }

  /// Formats the unit label localized for [IbadahUnit].
  static String formatUnit(IbadahUnit unit, LocalizedStrings strings) {
    switch (unit) {
      case IbadahUnit.prayers:
        return strings.prayersUnit;
      case IbadahUnit.pages:
        return strings.pagesUnit;
      case IbadahUnit.count:
        return strings.countUnit;
      case IbadahUnit.duas:
        return strings.duasUnit;
      case IbadahUnit.habits:
        return strings.habitsUnit;
    }
  }

  /// Formats date for history row items (e.g. `Fri, 2 May 2025` or `Today`).
  static String formatHistoryDate(
    DateTime date,
    DateTime today,
    LocalizedStrings strings,
  ) {
    final isToday = date.year == today.year &&
        date.month == today.month &&
        date.day == today.day;
    if (isToday) return strings.today;

    final weekday = ReportFormatters.weekdayShortName(date.weekday);
    final month = ReportFormatters.monthShortName(date.month);
    return '$weekday, ${date.day} $month ${date.year}';
  }

  /// Builds a [List<CompletionTrendPoint>] from [series] for weekly, monthly, and yearly detail charts.
  static List<CompletionTrendPoint> buildTrendPointsForDetail({
    required ReportPeriod period,
    required List<IbadahDailyPoint> series,
    required DateTime today,
    int? anchorYear,
  }) {
    if (period == ReportPeriod.yearly) {
      final year = anchorYear ?? (series.isNotEmpty ? series.first.date.year : today.year);
      // Group series into 12 calendar months (1 to 12)
      return List.generate(12, (index) {
        final month = index + 1;
        final monthPoints = series.where((p) => p.date.year == year && p.date.month == month);

        final monthCompleted = monthPoints.fold<int>(0, (sum, p) => sum + p.completed);
        final monthTarget = monthPoints.fold<int>(0, (sum, p) => sum + p.target);
        final percent = monthTarget > 0
            ? (monthCompleted / monthTarget * 100.0).clamp(0.0, 100.0)
            : 0.0;

        final isCurrentMonth = today.year == year && today.month == month;
        final startOfMonth = DateTime(year, month, 1);
        final endOfMonth = DateTime(year, month + 1, 0);

        return CompletionTrendPoint(
          periodStart: startOfMonth,
          periodEnd: endOfMonth,
          percent: percent,
          completed: monthCompleted,
          total: monthTarget,
          isCurrentBucket: isCurrentMonth,
        );
      });
    }

    // Daily, weekly or monthly: 1 point per series item
    return series.map((p) {
      final isCurrent = p.date.year == today.year &&
          p.date.month == today.month &&
          p.date.day == today.day;

      return CompletionTrendPoint(
        periodStart: p.date,
        periodEnd: p.date,
        percent: p.percent,
        completed: p.completed,
        total: p.target,
        isCurrentBucket: isCurrent,
      );
    }).toList();
  }
}
