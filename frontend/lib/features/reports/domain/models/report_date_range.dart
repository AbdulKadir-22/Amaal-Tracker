import 'report_period.dart';

/// Represents an immutable calendar date range for a report.
///
/// Business rules:
/// - [start] and [end] are date-only instances normalized to local midnight (00:00).
/// - [end] is INCLUSIVE.
/// - [anchor] represents the reference date the user navigated to.
/// - Navigation to the future is blocked via [canGoNext].
/// - Iteration over days is DST-safe using `DateTime(y, m, d + i)`.
class ReportDateRange {
  /// The period granularity (daily, weekly, monthly, yearly).
  final ReportPeriod period;

  /// Start date of the range (inclusive, 00:00 local).
  final DateTime start;

  /// End date of the range (inclusive, 00:00 local).
  final DateTime end;

  /// The anchor date navigated to within this period (00:00 local).
  final DateTime anchor;

  /// Creates a normalized [ReportDateRange].
  ReportDateRange({
    required this.period,
    required DateTime start,
    required DateTime end,
    required DateTime anchor,
  })  : start = _normalize(start),
        end = _normalize(end),
        anchor = _normalize(anchor) {
    if (this.start.isAfter(this.end)) {
      throw ArgumentError('start date (${this.start}) cannot be after end date (${this.end})');
    }
  }

  /// Factory constructing a calendar-correct [ReportDateRange] for [period] around [anchor].
  ///
  /// - [ReportPeriod.daily]: start = end = anchor.
  /// - [ReportPeriod.weekly]: standard week containing [anchor] starting on [weekStartDay]
  ///   (defaults to Monday [DateTime.monday]) and ending 6 days later (Sunday).
  /// - [ReportPeriod.monthly]: 1st of anchor's month to last day of anchor's month (leap-year aware).
  /// - [ReportPeriod.yearly]: Jan 1 to Dec 31 of anchor's year.
  factory ReportDateRange.forPeriod(
    ReportPeriod period,
    DateTime anchor, {
    int weekStartDay = DateTime.monday,
  }) {
    final normAnchor = _normalize(anchor);

    switch (period) {
      case ReportPeriod.daily:
        return ReportDateRange(
          period: period,
          start: normAnchor,
          end: normAnchor,
          anchor: normAnchor,
        );

      case ReportPeriod.weekly:
        // Calculate days to subtract to reach the week start day
        final daysFromStart = (normAnchor.weekday - weekStartDay) % 7;
        final start = DateTime(
          normAnchor.year,
          normAnchor.month,
          normAnchor.day - daysFromStart,
        );
        final end = DateTime(
          start.year,
          start.month,
          start.day + 6,
        );
        return ReportDateRange(
          period: period,
          start: start,
          end: end,
          anchor: normAnchor,
        );

      case ReportPeriod.monthly:
        final start = DateTime(normAnchor.year, normAnchor.month, 1);
        // Day 0 of next month is the last day of the current month
        final end = DateTime(normAnchor.year, normAnchor.month + 1, 0);
        return ReportDateRange(
          period: period,
          start: start,
          end: end,
          anchor: normAnchor,
        );

      case ReportPeriod.yearly:
        final start = DateTime(normAnchor.year, 1, 1);
        final end = DateTime(normAnchor.year, 12, 31);
        return ReportDateRange(
          period: period,
          start: start,
          end: end,
          anchor: normAnchor,
        );
    }
  }

  /// Total number of days spanning from [start] to [end] inclusive.
  int get dayCount {
    // End is inclusive, so count is difference + 1
    // We compute via calendar day arithmetic to avoid DST skew
    return end.difference(start).inDays.abs() + 1;
  }

  /// Whether this range contains the given [today] date (or system today if omitted).
  bool isCurrent({DateTime? today}) {
    final target = _normalize(today ?? DateTime.now());
    return containsDate(target);
  }

  /// Checks if [date] falls within [start] and [end] inclusive.
  bool containsDate(DateTime date) {
    final norm = _normalize(date);
    return !norm.isBefore(start) && !norm.isAfter(end);
  }

  /// DST-safe iterable of every calendar date within this range.
  ///
  /// Constructed using `DateTime(y, m, d + i)` to guarantee proper calendar day steps.
  Iterable<DateTime> get days sync* {
    var i = 0;
    while (true) {
      final current = DateTime(start.year, start.month, start.day + i);
      if (current.isAfter(end)) break;
      yield current;
      i++;
    }
  }

  /// Returns the adjacent preceding [ReportDateRange] of the same [period].
  ///
  /// Calendar-correct: monthly moves to the previous month, yearly moves to previous year.
  ReportDateRange previous({int weekStartDay = DateTime.monday}) {
    switch (period) {
      case ReportPeriod.daily:
        final prevAnchor = DateTime(anchor.year, anchor.month, anchor.day - 1);
        return ReportDateRange.forPeriod(period, prevAnchor, weekStartDay: weekStartDay);

      case ReportPeriod.weekly:
        final prevAnchor = DateTime(anchor.year, anchor.month, anchor.day - 7);
        return ReportDateRange.forPeriod(period, prevAnchor, weekStartDay: weekStartDay);

      case ReportPeriod.monthly:
        // Stepping back 1 month calendar-wise: day clamped to previous month's length
        final targetMonthFirst = DateTime(anchor.year, anchor.month - 1, 1);
        final daysInPrevMonth = DateTime(targetMonthFirst.year, targetMonthFirst.month + 1, 0).day;
        final safeDay = anchor.day > daysInPrevMonth ? daysInPrevMonth : anchor.day;
        final prevAnchor = DateTime(targetMonthFirst.year, targetMonthFirst.month, safeDay);
        return ReportDateRange.forPeriod(period, prevAnchor, weekStartDay: weekStartDay);

      case ReportPeriod.yearly:
        // Leap day (Feb 29) handling when moving back a year
        final isLeapDay = anchor.month == 2 && anchor.day == 29;
        final prevAnchor = isLeapDay
            ? DateTime(anchor.year - 1, 2, 28)
            : DateTime(anchor.year - 1, anchor.month, anchor.day);
        return ReportDateRange.forPeriod(period, prevAnchor, weekStartDay: weekStartDay);
    }
  }

  /// Returns the adjacent succeeding [ReportDateRange] of the same [period].
  ///
  /// Calendar-correct: monthly moves to the next month, yearly moves to next year.
  ReportDateRange next({int weekStartDay = DateTime.monday}) {
    switch (period) {
      case ReportPeriod.daily:
        final nextAnchor = DateTime(anchor.year, anchor.month, anchor.day + 1);
        return ReportDateRange.forPeriod(period, nextAnchor, weekStartDay: weekStartDay);

      case ReportPeriod.weekly:
        final nextAnchor = DateTime(anchor.year, anchor.month, anchor.day + 7);
        return ReportDateRange.forPeriod(period, nextAnchor, weekStartDay: weekStartDay);

      case ReportPeriod.monthly:
        // Stepping forward 1 month calendar-wise: day clamped to next month's length
        final targetMonthFirst = DateTime(anchor.year, anchor.month + 1, 1);
        final daysInNextMonth = DateTime(targetMonthFirst.year, targetMonthFirst.month + 1, 0).day;
        final safeDay = anchor.day > daysInNextMonth ? daysInNextMonth : anchor.day;
        final nextAnchor = DateTime(targetMonthFirst.year, targetMonthFirst.month, safeDay);
        return ReportDateRange.forPeriod(period, nextAnchor, weekStartDay: weekStartDay);

      case ReportPeriod.yearly:
        final isLeapDay = anchor.month == 2 && anchor.day == 29;
        final nextAnchor = isLeapDay
            ? DateTime(anchor.year + 1, 2, 28)
            : DateTime(anchor.year + 1, anchor.month, anchor.day);
        return ReportDateRange.forPeriod(period, nextAnchor, weekStartDay: weekStartDay);
    }
  }

  /// Whether the user can navigate to the next period.
  ///
  /// Returns `false` if `next().start` is strictly after [today] (normalized).
  /// Reports must never navigate into the future.
  bool canGoNext({DateTime? today, int weekStartDay = DateTime.monday}) {
    final normToday = _normalize(today ?? DateTime.now());
    final nextRange = next(weekStartDay: weekStartDay);
    return !nextRange.start.isAfter(normToday);
  }

  /// Normalizes any [DateTime] to local midnight (00:00:00).
  static DateTime _normalize(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReportDateRange &&
          runtimeType == other.runtimeType &&
          period == other.period &&
          start == other.start &&
          end == other.end &&
          anchor == other.anchor;

  @override
  int get hashCode =>
      period.hashCode ^ start.hashCode ^ end.hashCode ^ anchor.hashCode;

  @override
  String toString() =>
      'ReportDateRange(period: $period, start: $start, end: $end, anchor: $anchor)';
}
