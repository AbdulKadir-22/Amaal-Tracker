import 'completion_rate_calculator.dart';
import 'ibadah_progress.dart';

/// Daily completion statistics for a single calendar day.
///
/// Business rules:
/// - [date] is normalized to midnight (00:00 local).
/// - [skipped] items are excluded from percentage calculation.
/// - [pending] items count towards total, but are NOT missed (in-progress day items).
/// - [byType] provides an optional breakdown per [IbadahType] for Report Detail screens.
class DailyCompletionStats {
  /// The calendar date of the stats (00:00 local).
  final DateTime date;

  /// Count of completed items on this date.
  final int completed;

  /// Count of missed items on this date.
  final int missed;

  /// Count of skipped items on this date.
  final int skipped;

  /// Count of pending items on this date.
  final int pending;

  /// Optional breakdown of progress by ibadah type.
  final Map<IbadahType, IbadahProgress> byType;

  /// Creates a [DailyCompletionStats] instance.
  DailyCompletionStats({
    required DateTime date,
    this.completed = 0,
    this.missed = 0,
    this.skipped = 0,
    this.pending = 0,
    this.byType = const {},
  }) : date = DateTime(date.year, date.month, date.day);

  /// Total count across all item statuses.
  int get total => completed + missed + skipped + pending;

  /// Total count excluding skipped items (the denominator for percentage calculation).
  int get countedTotal => total - skipped;

  /// Completion percentage (0.0 to 100.0).
  ///
  /// Evaluated as `completed / (total - skipped) * 100`.
  /// Returns 0.0 when [countedTotal] is 0.
  double get completionPercent => CompletionRateCalculator.calculatePercent(
        completed: completed,
        total: total,
        skipped: skipped,
      );

  /// Completion ratio (0.0 to 1.0).
  ///
  /// Evaluated as `completed / (total - skipped)`.
  /// Returns 0.0 when [countedTotal] is 0.
  double get completionRatio => CompletionRateCalculator.calculateRatio(
        completed: completed,
        total: total,
        skipped: skipped,
      );

  /// Whether there is any tracked data for this date.
  bool get hasData => total > 0;

  /// Creates an empty stats entry for a given [date].
  factory DailyCompletionStats.empty(DateTime date) {
    return DailyCompletionStats(
      date: date,
      completed: 0,
      missed: 0,
      skipped: 0,
      pending: 0,
      byType: const {},
    );
  }

  /// Creates a copy of this instance with updated values.
  DailyCompletionStats copyWith({
    DateTime? date,
    int? completed,
    int? missed,
    int? skipped,
    int? pending,
    Map<IbadahType, IbadahProgress>? byType,
  }) {
    return DailyCompletionStats(
      date: date ?? this.date,
      completed: completed ?? this.completed,
      missed: missed ?? this.missed,
      skipped: skipped ?? this.skipped,
      pending: pending ?? this.pending,
      byType: byType ?? this.byType,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DailyCompletionStats &&
          runtimeType == other.runtimeType &&
          date == other.date &&
          completed == other.completed &&
          missed == other.missed &&
          skipped == other.skipped &&
          pending == other.pending;

  @override
  int get hashCode =>
      date.hashCode ^
      completed.hashCode ^
      missed.hashCode ^
      skipped.hashCode ^
      pending.hashCode;

  @override
  String toString() =>
      'DailyCompletionStats(date: $date, completed: $completed, missed: $missed, skipped: $skipped, pending: $pending, percent: ${completionPercent.toStringAsFixed(1)}%)';
}
