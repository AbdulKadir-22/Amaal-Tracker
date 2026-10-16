import '../models/daily_completion_stats.dart';
import '../models/ibadah_progress.dart';
import '../models/report_date_range.dart';
import '../models/report_summary.dart';

/// Contract for fetching aggregated reports statistics.
///
/// Phase 2 will implement this by querying the respective Salah, Quran,
/// Zikr, Dua, and Habits repositories.
///
/// Methods throw standard exceptions (e.g. [Exception] or module-specific errors)
/// on underlying database or network failures.
abstract class ReportsRepository {
  /// Fetches the overall [ReportSummary] aggregated across all ibadah modules
  /// for the specified [range].
  ///
  /// Throws [Exception] if fetching or aggregating data fails.
  Future<ReportSummary> getReportSummary(ReportDateRange range);

  /// Fetches ibadah progress broken down by each [IbadahType] for the specified [range].
  ///
  /// Always returns all 5 types in fixed order:
  /// 1. [IbadahType.salah]
  /// 2. [IbadahType.quran]
  /// 3. [IbadahType.dhikr]
  /// 4. [IbadahType.duas]
  /// 5. [IbadahType.habits]
  ///
  /// Throws [Exception] if fetching data fails.
  Future<List<IbadahProgress>> getIbadahProgress(ReportDateRange range);

  /// Fetches day-by-day [DailyCompletionStats] for every date within [range] inclusive.
  ///
  /// Must return one entry per day in [range] sorted by date ascending, including
  /// days with zero data.
  ///
  /// Throws [Exception] if fetching data fails.
  Future<List<DailyCompletionStats>> getDailyCompletionStats(ReportDateRange range);

  /// Fetches historical day-by-day stats for the past [days] (default 365) up to [referenceDate].
  /// Used for overall streak calculation and all-time totals.
  Future<List<DailyCompletionStats>> getHistoricalDailyStats({
    DateTime? referenceDate,
    int days = 365,
  }) async => const [];
}


