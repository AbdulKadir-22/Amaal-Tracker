import '../../../../app/localization/app_strings_localized.dart';
import '../../domain/models/completion_trend_point.dart';
import '../../domain/models/ibadah_progress.dart';
import '../../domain/models/report_date_range.dart';
import '../../domain/models/report_period.dart';

/// Formatting utilities for reports presentation.
///
/// Contains pure static methods for date range formatting, trend bucket labeling,
/// number formatting with digit grouping, percentage clamping and rounding,
/// and localized unit text.
abstract class ReportFormatters {
  static const List<String> _shortMonths = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static const List<String> _fullMonths = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  static const List<String> _shortWeekdays = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  /// Returns 3-letter abbreviated month name (1-indexed: 1 = Jan, 12 = Dec).
  static String monthShortName(int month) {
    if (month < 1 || month > 12) return '';
    return _shortMonths[month - 1];
  }

  /// Returns full month name (1-indexed: 1 = January, 12 = December).
  static String monthFullName(int month) {
    if (month < 1 || month > 12) return '';
    return _fullMonths[month - 1];
  }

  /// Returns 3-letter weekday name (1 = Mon, 7 = Sun matching [DateTime.monday]).
  static String weekdayShortName(int weekday) {
    if (weekday < 1 || weekday > 7) return '';
    return _shortWeekdays[weekday - 1];
  }

  /// Formats a [ReportDateRange] for the date navigator header based on its [ReportPeriod].
  ///
  /// Examples:
  /// - Daily: `2 May 2025`
  /// - Weekly (same month): `12 May to 18 May 2025`
  /// - Weekly (month boundary): `28 Apr to 4 May 2025`
  /// - Weekly (year boundary): `29 Dec 2024 to 4 Jan 2025`
  /// - Monthly: `May 2025`
  /// - Yearly: `2025`
  static String formatDateRange(ReportDateRange range) {
    switch (range.period) {
      case ReportPeriod.daily:
        final date = range.anchor;
        return '${date.day} ${monthShortName(date.month)} ${date.year}';

      case ReportPeriod.weekly:
        final start = range.start;
        final end = range.end;
        if (start.year != end.year) {
          return '${start.day} ${monthShortName(start.month)} ${start.year} to ${end.day} ${monthShortName(end.month)} ${end.year}';
        }
        return '${start.day} ${monthShortName(start.month)} to ${end.day} ${monthShortName(end.month)} ${end.year}';

      case ReportPeriod.monthly:
        return '${monthFullName(range.anchor.month)} ${range.anchor.year}';

      case ReportPeriod.yearly:
        return '${range.anchor.year}';
    }
  }

  /// Returns the X-axis label for a [CompletionTrendPoint] based on [period].
  ///
  /// - Daily / Weekly: short weekday (e.g. `Mon`, `Tue`)
  /// - Monthly: day of month (e.g. `1`, `5`, `10`)
  /// - Yearly: short month (e.g. `Jan`, `Feb`)
  static String formatTrendBucketXLabel(
    CompletionTrendPoint point,
    ReportPeriod period,
  ) {
    switch (period) {
      case ReportPeriod.daily:
      case ReportPeriod.weekly:
        return weekdayShortName(point.periodStart.weekday);

      case ReportPeriod.monthly:
        return '${point.periodStart.day}';

      case ReportPeriod.yearly:
        return monthShortName(point.periodStart.month);
    }
  }

  /// Formats a completion percentage safely to an integer percent string.
  ///
  /// Clamps to `0..100`. Returns `'0%'` for `NaN` or infinite values.
  static String formatPercent(double percent) {
    if (percent.isNaN || percent.isInfinite) return '0%';
    final clamped = percent.clamp(0.0, 100.0);
    return '${clamped.round()}%';
  }

  /// Formats an integer with standard thousands separators (e.g. `1,250`).
  static String formatNumber(int number) {
    final str = number.abs().toString();
    final buffer = StringBuffer();
    final len = str.length;
    for (int i = 0; i < len; i++) {
      if (i > 0 && (len - i) % 3 == 0) {
        buffer.write(',');
      }
      buffer.write(str[i]);
    }
    return number < 0 ? '-${buffer.toString()}' : buffer.toString();
  }

  /// Formats completed vs target counts as `completed / target` (e.g. `4 / 5`, `320 / 500`).
  static String formatRatio(int completed, int target) {
    return '${formatNumber(completed)} / ${formatNumber(target)}';
  }

  /// Formats the right-side value string for an [IbadahProgress] tile.
  ///
  /// Shows `completed / target` when a goal is defined, or localized `noGoal` when not.
  static String formatIbadahProgressValue(
    IbadahProgress progress,
    LocalizedStrings strings,
  ) {
    if (!progress.hasTarget) {
      return strings.noGoal;
    }
    return formatRatio(progress.completed, progress.target);
  }

  /// Formats the overview card header title based on active [period].
  static String formatOverviewTitle(
    ReportPeriod period,
    LocalizedStrings strings,
  ) {
    switch (period) {
      case ReportPeriod.daily:
        return strings.dailyOverview;
      case ReportPeriod.weekly:
        return strings.weeklyOverview;
      case ReportPeriod.monthly:
        return strings.monthlyOverview;
      case ReportPeriod.yearly:
        return strings.yearlyOverview;
    }
  }

  /// Formats the trailing label for the Completion Trend chart based on [period].
  static String formatTrendTrailingLabel(
    ReportPeriod period,
    LocalizedStrings strings,
  ) {
    switch (period) {
      case ReportPeriod.daily:
        return strings.last7Days;
      case ReportPeriod.weekly:
        return strings.thisWeek;
      case ReportPeriod.monthly:
        return strings.thisMonth;
      case ReportPeriod.yearly:
        return strings.thisYear;
    }
  }
}
