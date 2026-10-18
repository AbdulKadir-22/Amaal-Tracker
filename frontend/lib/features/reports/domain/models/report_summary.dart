import 'completion_rate_calculator.dart';
import 'report_date_range.dart';

/// Aggregated summary statistics for a given [range].
///
/// Business rules:
/// - [skipped] items are strictly excluded from the completion percentage.
/// - [pending] items represent scheduled items for today that are not yet done.
///   Pending is NOT missed.
/// - [total] = [completed] + [missed] + [skipped] + [pending].
/// - [countedTotal] = [total] - [skipped].
/// - [completionPercent] = [countedTotal] == 0 ? 0 : [completed] / [countedTotal] * 100, clamped.
/// - [completionRatio] = [countedTotal] == 0 ? 0 : [completed] / [countedTotal], clamped.
/// - [hasData] = [total] > 0.
class ReportSummary {
  /// The date range this summary covers.
  final ReportDateRange range;

  /// Number of completed items.
  final int completed;

  /// Number of missed items.
  final int missed;

  /// Number of skipped items (e.g. period mode or validly skipped habits).
  final int skipped;

  /// Number of pending items scheduled for today that are not yet resolved.
  final int pending;

  /// Creates a [ReportSummary] instance.
  const ReportSummary({
    required this.range,
    this.completed = 0,
    this.missed = 0,
    this.skipped = 0,
    this.pending = 0,
  });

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

  /// Whether there is any tracked data in this summary.
  bool get hasData => total > 0;

  /// Returns a copy of this summary with updated values.
  ReportSummary copyWith({
    ReportDateRange? range,
    int? completed,
    int? missed,
    int? skipped,
    int? pending,
  }) {
    return ReportSummary(
      range: range ?? this.range,
      completed: completed ?? this.completed,
      missed: missed ?? this.missed,
      skipped: skipped ?? this.skipped,
      pending: pending ?? this.pending,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReportSummary &&
          runtimeType == other.runtimeType &&
          range == other.range &&
          completed == other.completed &&
          missed == other.missed &&
          skipped == other.skipped &&
          pending == other.pending;

  @override
  int get hashCode =>
      range.hashCode ^
      completed.hashCode ^
      missed.hashCode ^
      skipped.hashCode ^
      pending.hashCode;

  @override
  String toString() =>
      'ReportSummary(range: $range, completed: $completed, missed: $missed, skipped: $skipped, pending: $pending, percent: ${completionPercent.toStringAsFixed(1)}%)';
}
