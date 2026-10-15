import '../../domain/models/daily_completion_stats.dart';
import '../../domain/models/ibadah_progress.dart';
import '../../domain/models/report_date_range.dart';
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
}
