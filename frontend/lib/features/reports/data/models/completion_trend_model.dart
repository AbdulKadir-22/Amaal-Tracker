import '../../domain/models/completion_trend_point.dart';

/// Data Transfer Object representing a single point or bucket on the completion trend chart.
///
/// Note: While the Phase 1 use case dynamically constructs [CompletionTrendPoint]s from
/// daily completion stats, this model serves as the data layer representation of an
/// aggregated percentage point if needed.
class CompletionTrendModel {
  final DateTime periodStart;
  final DateTime periodEnd;
  final double percent;
  final int completed;
  final int total;
  final bool isCurrentBucket;

  CompletionTrendModel({
    required DateTime periodStart,
    required DateTime periodEnd,
    required this.percent,
    required this.completed,
    required this.total,
    this.isCurrentBucket = false,
  })  : periodStart = DateTime(periodStart.year, periodStart.month, periodStart.day),
        periodEnd = DateTime(periodEnd.year, periodEnd.month, periodEnd.day);

  /// Converts this DTO to the pure domain [CompletionTrendPoint] entity.
  CompletionTrendPoint toDomain() {
    return CompletionTrendPoint(
      periodStart: periodStart,
      periodEnd: periodEnd,
      percent: percent,
      completed: completed,
      total: total,
      isCurrentBucket: isCurrentBucket,
    );
  }

  /// Creates a DTO from a pure domain [CompletionTrendPoint] entity.
  factory CompletionTrendModel.fromDomain(CompletionTrendPoint point) {
    return CompletionTrendModel(
      periodStart: point.periodStart,
      periodEnd: point.periodEnd,
      percent: point.percent,
      completed: point.completed,
      total: point.total,
      isCurrentBucket: point.isCurrentBucket,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CompletionTrendModel &&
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
}
