import '../models/quran_progress_summary.dart';
import '../models/report_period.dart';
import '../repositories/quran_dhikr_report_repository.dart';

/// Use case retrieving aggregated [QuranProgressSummary] for a given sub-period.
class GetQuranProgressSummaryUseCase {
  final QuranDhikrReportRepository _repository;

  const GetQuranProgressSummaryUseCase(this._repository);

  Future<QuranProgressSummary> call({
    required ReportPeriod period,
    DateTime? referenceDate,
  }) {
    return _repository.getQuranSummary(
      period: period,
      referenceDate: referenceDate,
    );
  }
}
