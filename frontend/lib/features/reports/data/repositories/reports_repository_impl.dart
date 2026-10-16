import '../../domain/models/daily_completion_stats.dart';
import '../../domain/models/ibadah_progress.dart';
import '../../domain/models/report_date_range.dart';
import '../../domain/models/report_period.dart';
import '../../domain/models/report_summary.dart';
import '../../domain/repositories/reports_repository.dart';
import '../datasources/reports_local_datasource.dart';

/// Implementation of [ReportsRepository] fulfilling the Phase 1 domain contract.
///
/// Uses [ReportsLocalDataSource] as the single source of truth for all reports data,
/// guaranteeing that summary, ibadah progress, and daily stats are strictly consistent.
class ReportsRepositoryImpl implements ReportsRepository {
  final ReportsLocalDataSource _localDataSource;

  const ReportsRepositoryImpl({
    required ReportsLocalDataSource localDataSource,
  }) : _localDataSource = localDataSource;

  @override
  Future<ReportSummary> getReportSummary(ReportDateRange range) async {
    final bundle = await _localDataSource.aggregateRange(range);
    return bundle.summary;
  }

  @override
  Future<List<IbadahProgress>> getIbadahProgress(ReportDateRange range) async {
    final bundle = await _localDataSource.aggregateRange(range);
    return bundle.ibadahProgress;
  }

  @override
  Future<List<DailyCompletionStats>> getDailyCompletionStats(ReportDateRange range) async {
    final bundle = await _localDataSource.aggregateRange(range);
    return bundle.dailyStats;
  }

  @override
  Future<List<DailyCompletionStats>> getHistoricalDailyStats({
    DateTime? referenceDate,
    int days = 365,
  }) async {
    final now = referenceDate ?? DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final start = today.subtract(Duration(days: days));
    final range = ReportDateRange(
      period: ReportPeriod.yearly,
      start: start,
      end: today,
      anchor: today,
    );
    final bundle = await _localDataSource.aggregateRange(range);
    return bundle.dailyStats;
  }
}
