/// Represents a single discrete bar point in the Completion Trend chart.
///
/// Business rules:
/// - [periodStart] and [periodEnd] are date-only instances normalized to local midnight.
///   They are equal for daily buckets. [periodEnd] is inclusive.
/// - [percent] is the aggregated completion percentage (0.0 to 100.0) for this bucket.
/// - [completed] and [total] represent raw item counts in this bucket.
/// - [isCurrentBucket] indicates whether the bucket spans or contains the current date.
class CompletionTrendPoint {
  /// Start of the bucket period (inclusive, 00:00 local).
  final DateTime periodStart;

  /// End of the bucket period (inclusive, 00:00 local).
  final DateTime periodEnd;

  /// Completion percentage (0.0 to 100.0) for this bucket.
  final double percent;

  /// Total count of completed items in this bucket.
  final int completed;

  /// Total count of all items (or counted items) in this bucket.
  final int total;

  /// Whether this bucket represents or contains the current active date.
  final bool isCurrentBucket;

  /// Creates a [CompletionTrendPoint] instance.
  CompletionTrendPoint({
    required DateTime periodStart,
    required DateTime periodEnd,
    required this.percent,
    required this.completed,
    required this.total,
    this.isCurrentBucket = false,
  })  : periodStart = DateTime(periodStart.year, periodStart.month, periodStart.day),
        periodEnd = DateTime(periodEnd.year, periodEnd.month, periodEnd.day);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CompletionTrendPoint &&
          runtimeType == other.runtimeType &&
          periodStart == other.periodStart &&
          periodEnd == other.periodEnd &&
          percent == other.percent &&
          completed == other.completed &&
          total == other.total &&
          isCurrentBucket == other.isCurrentBucket;

  @override
  int get hashCode =>
      periodStart.hashCode ^
      periodEnd.hashCode ^
      percent.hashCode ^
      completed.hashCode ^
      total.hashCode ^
      isCurrentBucket.hashCode;

  @override
  String toString() =>
      'CompletionTrendPoint(start: $periodStart, end: $periodEnd, percent: ${percent.toStringAsFixed(1)}%, completed: $completed, total: $total, isCurrent: $isCurrentBucket)';
}
