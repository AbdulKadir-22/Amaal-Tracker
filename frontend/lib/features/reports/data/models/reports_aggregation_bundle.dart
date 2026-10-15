import '../../domain/models/daily_completion_stats.dart';
import '../../domain/models/ibadah_progress.dart';
import '../../domain/models/report_date_range.dart';
import '../../domain/models/report_summary.dart';

/// Container representing the single source of truth aggregation across a date range.
class ReportsAggregationBundle {
  final ReportDateRange range;
  final List<DailyCompletionStats> dailyStats;
  final ReportSummary summary;
  final List<IbadahProgress> ibadahProgress;

  const ReportsAggregationBundle({
    required this.range,
    required this.dailyStats,
    required this.summary,
    required this.ibadahProgress,
  });
}
