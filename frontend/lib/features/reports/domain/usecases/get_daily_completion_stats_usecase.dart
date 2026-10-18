import '../models/daily_completion_stats.dart';
import '../models/report_date_range.dart';
import '../repositories/reports_repository.dart';

/// Use case to fetch day-by-day completion statistics for a given [ReportDateRange].
///
/// Business rules:
/// - Guarantees stats are sorted chronologically by date ascending.
/// - Returns one entry per day in [range] (inclusive), filling missing dates with empty stats.
class GetDailyCompletionStatsUseCase {
  final ReportsRepository _repository;

  const GetDailyCompletionStatsUseCase(this._repository);

  /// Fetches daily statistics from the repository for [range].
  Future<List<DailyCompletionStats>> call(ReportDateRange range) async {
    final stats = await _repository.getDailyCompletionStats(range);

    // Map by normalized date string (yyyy-MM-dd)
    final statsMap = <String, DailyCompletionStats>{};
    for (final s in stats) {
      statsMap[_dateKey(s.date)] = s;
    }

    // Ensure every single day in range has an entry, sorted ascending
    final result = <DailyCompletionStats>[];
    for (final day in range.days) {
      final key = _dateKey(day);
      result.add(statsMap[key] ?? DailyCompletionStats.empty(day));
    }

    result.sort((a, b) => a.date.compareTo(b.date));
    return result;
  }

  String _dateKey(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }
}
