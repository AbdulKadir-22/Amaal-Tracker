import '../models/daily_completion_stats.dart';
import '../models/ibadah_progress.dart';
import '../models/report_date_range.dart';
import '../models/report_period.dart';
import '../models/share_card_data.dart';
import '../models/share_options.dart';
import '../models/total_ibadah_stats.dart';
import '../repositories/reports_repository.dart';
import '../services/badge_evaluator.dart';
import 'calculate_overall_streak_usecase.dart';

/// Usecase to assemble [ShareCardData] for preview and export.
class GetShareCardDataUseCase {
  final ReportsRepository _repository;
  final CalculateOverallStreakUseCase _calculateStreakUseCase;
  final BadgeEvaluator _badgeEvaluator;

  const GetShareCardDataUseCase({
    required ReportsRepository repository,
    CalculateOverallStreakUseCase calculateStreakUseCase =
        const CalculateOverallStreakUseCase(),
    BadgeEvaluator badgeEvaluator = const BadgeEvaluator(),
  })  : _repository = repository,
        _calculateStreakUseCase = calculateStreakUseCase,
        _badgeEvaluator = badgeEvaluator;

  Future<ShareCardData> call({
    required ShareOptions options,
    DateTime? referenceDate,
  }) async {
    final now = referenceDate ?? DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final range = ReportDateRange.forPeriod(options.period, today);

    final results = await Future.wait([
      _repository.getIbadahProgress(range),
      _repository.getHistoricalDailyStats(referenceDate: today),
    ]);

    final ibadahList = results[0] as List<IbadahProgress>;
    final historicalStats = results[1] as List<DailyCompletionStats>;

    final streak = _calculateStreakUseCase(
      stats: historicalStats,
      referenceDate: today,
    );

    // Compute totals for badges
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

    final achievements = _badgeEvaluator.evaluate(
      overallStreak: streak,
      totals: totals,
      history: historicalStats,
      referenceDate: today,
    );

    final earnedBadges = achievements.badges.where((b) => b.isEarned).take(3).toList();

    // Map ibadah values by type
    final progressMap = {for (final p in ibadahList) p.type: p};

    final salah = progressMap[IbadahType.salah];
    final quran = progressMap[IbadahType.quran];
    final dhikr = progressMap[IbadahType.dhikr];
    final habits = progressMap[IbadahType.habits];

    final salahText = salah != null && salah.target > 0
        ? '${salah.completed} / ${salah.target}'
        : '${salah?.completed ?? 0}';

    final quranText = '${quran?.completed ?? 0}';
    final dhikrText = '${dhikr?.completed ?? 0}';

    final habitsText = habits != null && habits.target > 0
        ? '${habits.completed} / ${habits.target}'
        : '${habits?.completed ?? 0}';

    return ShareCardData(
      periodLabel: _periodDisplayName(options.period),
      salahText: salahText,
      quranPagesText: quranText,
      dhikrCountText: dhikrText,
      habitsText: habitsText,
      currentStreak: streak.currentStreak,
      longestStreak: streak.longestStreak,
      earnedBadges: earnedBadges,
      options: options,
    );
  }

  static String _periodDisplayName(ReportPeriod period) {
    switch (period) {
      case ReportPeriod.daily:
        return 'Today';
      case ReportPeriod.weekly:
        return 'This Week';
      case ReportPeriod.monthly:
        return 'This Month';
      case ReportPeriod.yearly:
        return 'This Year';
    }
  }
}
