import 'package:flutter/foundation.dart';
import 'day_status.dart';
import 'ibadah_progress.dart';
import 'overall_streak_result.dart';
import 'report_summary.dart';
import 'total_ibadah_stats.dart';

/// Aggregated progress snapshot used across Overview, Achievements, and Share screens.
@immutable
class OverallProgressSummary {
  /// Overall all-time and current streak result.
  final OverallStreakResult streak;

  /// All-time ibadah totals.
  final TotalIbadahStats totals;

  /// Summary of items tracked for today.
  final ReportSummary todaySummary;

  /// List of 7 day statuses for the current week (Mon-Sun).
  final List<DayStatus> thisWeekDays;

  /// Count of qualifying days this week so far.
  final int completedDaysThisWeek;

  /// Progress breakdown per ibadah type for the current week.
  final List<IbadahProgress> thisWeekIbadahProgress;

  const OverallProgressSummary({
    this.streak = const OverallStreakResult(),
    this.totals = const TotalIbadahStats(),
    required this.todaySummary,
    this.thisWeekDays = const [],
    this.completedDaysThisWeek = 0,
    this.thisWeekIbadahProgress = const [],
  });

  /// Completion percentage for today (0.0 to 100.0).
  double get todayCompletionPercent => todaySummary.completionPercent;

  /// Formatted string representing today's completed vs counted items e.g. "4 / 6".
  String get todayCompletionFraction =>
      '${todaySummary.completed} / ${todaySummary.countedTotal}';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is OverallProgressSummary &&
          runtimeType == other.runtimeType &&
          streak == other.streak &&
          totals == other.totals &&
          todaySummary == other.todaySummary &&
          listEquals(thisWeekDays, other.thisWeekDays) &&
          completedDaysThisWeek == other.completedDaysThisWeek &&
          listEquals(thisWeekIbadahProgress, other.thisWeekIbadahProgress);

  @override
  int get hashCode =>
      streak.hashCode ^
      totals.hashCode ^
      todaySummary.hashCode ^
      thisWeekDays.hashCode ^
      completedDaysThisWeek.hashCode ^
      thisWeekIbadahProgress.hashCode;
}
