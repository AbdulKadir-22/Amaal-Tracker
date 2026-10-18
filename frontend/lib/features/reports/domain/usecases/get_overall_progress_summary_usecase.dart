import '../models/daily_completion_stats.dart';
import '../models/day_status.dart';
import '../models/ibadah_progress.dart';
import '../models/overall_progress_summary.dart';
import '../models/report_date_range.dart';
import '../models/report_period.dart';
import '../models/report_summary.dart';
import '../models/total_ibadah_stats.dart';
import '../repositories/reports_repository.dart';
import 'calculate_overall_streak_usecase.dart';

/// Usecase to assemble a complete [OverallProgressSummary] snapshot.
///
/// Coordinates bounded historical queries, executes the shared streak algorithm,
/// computes all-time totals, today's summary, and this week's day strip statuses.
class GetOverallProgressSummaryUseCase {
  final ReportsRepository _repository;
  final CalculateOverallStreakUseCase _calculateStreakUseCase;

  const GetOverallProgressSummaryUseCase({
    required ReportsRepository repository,
    CalculateOverallStreakUseCase calculateStreakUseCase =
        const CalculateOverallStreakUseCase(),
  })  : _repository = repository,
        _calculateStreakUseCase = calculateStreakUseCase;

  Future<OverallProgressSummary> call({DateTime? referenceDate}) async {
    final now = referenceDate ?? DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final todayRange = ReportDateRange.forPeriod(ReportPeriod.daily, today);
    final weekRange = ReportDateRange.forPeriod(ReportPeriod.weekly, today);

    // Concurrently fetch historical stats, today's summary, and this week's progress
    final historicalFuture = _repository.getHistoricalDailyStats(referenceDate: today);
    final todaySummaryFuture = _repository.getReportSummary(todayRange);
    final weekDailyStatsFuture = _repository.getDailyCompletionStats(weekRange);
    final weekProgressFuture = _repository.getIbadahProgress(weekRange);

    final results = await Future.wait([
      historicalFuture,
      todaySummaryFuture,
      weekDailyStatsFuture,
      weekProgressFuture,
    ]);

    final historicalStats = results[0] as List<DailyCompletionStats>;
    final todaySummary = results[1] as ReportSummary;
    final weekDailyStats = results[2] as List<DailyCompletionStats>;
    final weekIbadahProgress = results[3] as List<IbadahProgress>;

    // 1. Calculate overall streak
    final streak = _calculateStreakUseCase(
      stats: historicalStats,
      referenceDate: today,
    );

    // 2. Compute all-time totals
    int totalCompleted = 0;
    int totalPrayers = 0;
    int totalQuranPages = 0;
    int totalDhikrCount = 0;
    int totalHabits = 0;

    for (final s in historicalStats) {
      totalCompleted += s.completed;
      totalPrayers += s.byType[IbadahType.salah]?.completed ?? 0;
      totalQuranPages += s.byType[IbadahType.quran]?.completed ?? 0;
      totalDhikrCount += s.byType[IbadahType.dhikr]?.completed ?? 0;
      totalHabits += s.byType[IbadahType.habits]?.completed ?? 0;
    }

    final totals = TotalIbadahStats(
      totalCompleted: totalCompleted,
      totalPrayers: totalPrayers,
      totalQuranPages: totalQuranPages,
      totalDhikrCount: totalDhikrCount,
      totalHabits: totalHabits,
    );

    // 3. Map this week's day statuses
    final thisWeekDays = weekDailyStats
        .map((s) => DayStatus.fromDailyStats(s, today: today))
        .toList();

    final completedDaysThisWeek =
        thisWeekDays.where((d) => d.isQualifying).length;

    return OverallProgressSummary(
      streak: streak,
      totals: totals,
      todaySummary: todaySummary,
      thisWeekDays: thisWeekDays,
      completedDaysThisWeek: completedDaysThisWeek,
      thisWeekIbadahProgress: weekIbadahProgress,
    );
  }
}
