import '../models/achievements_data.dart';
import '../models/badge_category.dart';
import '../models/daily_completion_stats.dart';
import '../models/ibadah_progress.dart';
import '../models/total_ibadah_stats.dart';
import '../repositories/reports_repository.dart';
import '../services/badge_evaluator.dart';
import 'calculate_overall_streak_usecase.dart';

/// Usecase to evaluate and retrieve achievements data.
class GetAchievementsUseCase {
  final ReportsRepository _repository;
  final CalculateOverallStreakUseCase _calculateStreakUseCase;
  final BadgeEvaluator _badgeEvaluator;

  const GetAchievementsUseCase({
    required ReportsRepository repository,
    CalculateOverallStreakUseCase calculateStreakUseCase =
        const CalculateOverallStreakUseCase(),
    BadgeEvaluator badgeEvaluator = const BadgeEvaluator(),
  })  : _repository = repository,
        _calculateStreakUseCase = calculateStreakUseCase,
        _badgeEvaluator = badgeEvaluator;

  Future<AchievementsData> call({
    DateTime? referenceDate,
    BadgeCategory selectedCategory = BadgeCategory.all,
  }) async {
    final now = referenceDate ?? DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final historicalStats = await _repository.getHistoricalDailyStats(
      referenceDate: today,
    );

    final overallStreak = _calculateStreakUseCase(
      stats: historicalStats,
      referenceDate: today,
    );

    // Compute all-time totals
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

    // Calculate module-specific streaks from daily history
    final salahStreak = _computeModuleStreak(
      historicalStats,
      IbadahType.salah,
      today,
    );
    final dhikrStreak = _computeModuleStreak(
      historicalStats,
      IbadahType.dhikr,
      today,
    );
    final quranStreak = _computeModuleStreak(
      historicalStats,
      IbadahType.quran,
      today,
    );

    return _badgeEvaluator.evaluate(
      overallStreak: overallStreak,
      totals: totals,
      history: historicalStats,
      salahStreak: salahStreak,
      dhikrStreak: dhikrStreak,
      quranStreak: quranStreak,
      referenceDate: today,
      selectedCategory: selectedCategory,
    );
  }

  int _computeModuleStreak(
    List<DailyCompletionStats> history,
    IbadahType type,
    DateTime today,
  ) {
    final byDate = <DateTime, DailyCompletionStats>{
      for (final s in history) DateTime(s.date.year, s.date.month, s.date.day): s
    };

    bool isMet(DateTime d) {
      final s = byDate[d];
      if (s == null) return false;
      final p = s.byType[type];
      return p != null && p.target > 0 && p.completed >= p.target;
    }

    int streak = 0;
    DateTime checkDay = isMet(today) ? today : today.subtract(const Duration(days: 1));

    while (isMet(checkDay)) {
      streak++;
      checkDay = checkDay.subtract(const Duration(days: 1));
    }

    return streak;
  }
}
