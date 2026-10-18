import '../models/dhikr_progress_summary.dart';
import '../models/report_period.dart';
import '../repositories/quran_dhikr_report_repository.dart';

/// Use case retrieving aggregated [DhikrProgressSummary] for a given sub-period.
class GetDhikrProgressSummaryUseCase {
  final QuranDhikrReportRepository _repository;

  const GetDhikrProgressSummaryUseCase(this._repository);

  Future<DhikrProgressSummary> call({
    required ReportPeriod period,
    DateTime? referenceDate,
  }) {
    return _repository.getDhikrSummary(
      period: period,
      referenceDate: referenceDate,
    );
  }
}
