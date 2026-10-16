import '../models/dhikr_progress_summary.dart';
import '../models/quran_progress_summary.dart';
import '../models/report_period.dart';

/// Read-only domain contract for the Quran & Dhikr report slice.
///
/// Bridges the Reports feature with the underlying Quran and Zikr modules.
abstract class QuranDhikrReportRepository {
  /// Fetches the aggregated [QuranProgressSummary] for the selected sub-period [period].
  Future<QuranProgressSummary> getQuranSummary({
    required ReportPeriod period,
    DateTime? referenceDate,
  });

  /// Fetches the aggregated [DhikrProgressSummary] for the selected sub-period [period].
  Future<DhikrProgressSummary> getDhikrSummary({
    required ReportPeriod period,
    DateTime? referenceDate,
  });
}
