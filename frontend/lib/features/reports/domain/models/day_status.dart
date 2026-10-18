import 'package:flutter/foundation.dart';
import '../../data/reports_completion_policy.dart';
import 'daily_completion_stats.dart';

/// Represents the visual completion status of a day.
enum DayCompletionState {
  /// Qualifying day: completion percent meets or exceeds the qualifying threshold (100%).
  /// Represented by a filled green checkmark in the week strip.
  complete,

  /// Some progress made, but below the qualifying threshold (0% < percent < 100%).
  /// Represented by a half-filled ring in the week strip.
  partial,

  /// No progress made on a past day where items were scheduled.
  /// Represented by an empty or missed ring.
  none,

  /// Day has no scheduled items or is in the future.
  /// Represented by an empty ring.
  empty,
}

/// Domain model representing the completion status for a specific calendar date.
@immutable
class DayStatus {
  /// The normalized calendar date (00:00 local).
  final DateTime date;

  /// The visual completion state for this date.
  final DayCompletionState state;

  /// Completion percentage (0.0 to 100.0) from counted items.
  final double completionPercent;

  /// Completed items count.
  final int completed;

  /// Total scheduled items count (including skipped and pending).
  final int total;

  /// Skipped items count (excluded from denominator).
  final int skipped;

  /// Pending items count (today only).
  final int pending;

  /// Whether this day is today.
  final bool isToday;

  /// Whether this day is in the future relative to today.
  final bool isFuture;

  const DayStatus({
    required this.date,
    required this.state,
    this.completionPercent = 0.0,
    this.completed = 0,
    this.total = 0,
    this.skipped = 0,
    this.pending = 0,
    this.isToday = false,
    this.isFuture = false,
  });

  /// Count of items that count towards percentage (total - skipped).
  int get countedTotal => total - skipped;

  /// Whether this day counts as qualifying for streaks and weekly completion counts.
  bool get isQualifying => state == DayCompletionState.complete;

  /// Creates a [DayStatus] instance from a [DailyCompletionStats].
  factory DayStatus.fromDailyStats(
    DailyCompletionStats stats, {
    required DateTime today,
    double qualifyingThreshold = ReportsCompletionPolicy.qualifyingDayThresholdPercent,
  }) {
    final normDate = DateTime(stats.date.year, stats.date.month, stats.date.day);
    final normToday = DateTime(today.year, today.month, today.day);

    final isToday = normDate == normToday;
    final isFuture = normDate.isAfter(normToday);

    DayCompletionState state;

    if (isFuture) {
      state = DayCompletionState.empty;
    } else if (stats.countedTotal <= 0) {
      state = DayCompletionState.empty;
    } else if (stats.completionPercent >= qualifyingThreshold) {
      state = DayCompletionState.complete;
    } else if (stats.completionPercent > 0.0) {
      state = DayCompletionState.partial;
    } else {
      state = isToday ? DayCompletionState.empty : DayCompletionState.none;
    }

    return DayStatus(
      date: normDate,
      state: state,
      completionPercent: stats.completionPercent,
      completed: stats.completed,
      total: stats.total,
      skipped: stats.skipped,
      pending: stats.pending,
      isToday: isToday,
      isFuture: isFuture,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DayStatus &&
          runtimeType == other.runtimeType &&
          date == other.date &&
          state == other.state &&
          completionPercent == other.completionPercent &&
          completed == other.completed &&
          total == other.total &&
          skipped == other.skipped &&
          pending == other.pending &&
          isToday == other.isToday &&
          isFuture == other.isFuture;

  @override
  int get hashCode =>
      date.hashCode ^
      state.hashCode ^
      completionPercent.hashCode ^
      completed.hashCode ^
      total.hashCode ^
      skipped.hashCode ^
      pending.hashCode ^
      isToday.hashCode ^
      isFuture.hashCode;
}
