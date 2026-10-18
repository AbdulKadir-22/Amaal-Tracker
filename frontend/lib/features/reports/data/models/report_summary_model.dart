import '../../domain/models/report_date_range.dart';
import '../../domain/models/report_summary.dart';

/// Data Transfer Object representing [ReportSummary].
class ReportSummaryModel {
  final ReportDateRange range;
  final int completed;
  final int missed;
  final int skipped;
  final int pending;

  const ReportSummaryModel({
    required this.range,
    this.completed = 0,
    this.missed = 0,
    this.skipped = 0,
    this.pending = 0,
  });

  /// Converts this DTO to the pure domain [ReportSummary] entity.
  ReportSummary toDomain() {
    return ReportSummary(
      range: range,
      completed: completed,
      missed: missed,
      skipped: skipped,
      pending: pending,
    );
  }

  /// Creates a DTO from a pure domain [ReportSummary] entity.
  factory ReportSummaryModel.fromDomain(ReportSummary summary) {
    return ReportSummaryModel(
      range: summary.range,
      completed: summary.completed,
      missed: summary.missed,
      skipped: summary.skipped,
      pending: summary.pending,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReportSummaryModel &&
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
}
