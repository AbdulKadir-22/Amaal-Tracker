import '../models/report_date_range.dart';
import '../models/report_summary.dart';
import '../repositories/reports_repository.dart';

/// Use case to fetch overall report summary statistics for a given [ReportDateRange].
///
/// Business rules:
/// - Skipped items are excluded from percentage calculation.
/// - Pending items count toward total, but are not marked as missed.
class GetReportSummaryUseCase {
  final ReportsRepository _repository;

  const GetReportSummaryUseCase(this._repository);

  /// Fetches the overall [ReportSummary] from the repository for [range].
  Future<ReportSummary> call(ReportDateRange range) {
    return _repository.getReportSummary(range);
  }
}
