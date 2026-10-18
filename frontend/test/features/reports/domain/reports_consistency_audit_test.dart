import 'package:flutter_test/flutter_test.dart';

import 'package:amaal_tracker/features/reports/domain/models/day_status.dart';
import 'package:amaal_tracker/features/reports/domain/models/ibadah_progress.dart';
import 'package:amaal_tracker/features/reports/domain/models/overall_progress_summary.dart';
import 'package:amaal_tracker/features/reports/domain/models/overall_streak_result.dart';
import 'package:amaal_tracker/features/reports/domain/models/report_date_range.dart';
import 'package:amaal_tracker/features/reports/domain/models/report_period.dart';
import 'package:amaal_tracker/features/reports/domain/models/report_summary.dart';
import 'package:amaal_tracker/features/reports/domain/models/share_card_data.dart';
import 'package:amaal_tracker/features/reports/domain/models/share_options.dart';
import 'package:amaal_tracker/features/reports/domain/models/total_ibadah_stats.dart';
import 'package:amaal_tracker/features/reports/domain/services/badge_evaluator.dart';

void main() {
  group('Reports Consistency Audit (Milestone 6)', () {
    final fixedToday = DateTime(2025, 5, 2);
    final todayRange = ReportDateRange.forPeriod(ReportPeriod.daily, fixedToday);

    // ── Single Source of Truth dataset ──
    const salahProgress = IbadahProgress(
      type: IbadahType.salah,
      completed: 5,
      target: 5,
      unit: IbadahUnit.prayers,
    );
    const quranProgress = IbadahProgress(
      type: IbadahType.quran,
      completed: 12,
      target: 20,
      unit: IbadahUnit.pages,
    );
    const dhikrProgress = IbadahProgress(
      type: IbadahType.dhikr,
      completed: 320,
      target: 500,
      unit: IbadahUnit.count,
    );
    const habitsProgress = IbadahProgress(
      type: IbadahType.habits,
      completed: 3,
      target: 3,
      unit: IbadahUnit.habits,
    );

    // Today completion: 4 items completed, 1 missed, 0 skipped, 1 pending
    // Total counted = 4 + 1 + 1 = 6. 4/6 = 66.67% -> 67%
    final todaySummary = ReportSummary(
      range: todayRange,
      completed: 4,
      missed: 1,
      skipped: 0,
      pending: 1,
    );

    const overallStreak = OverallStreakResult(
      currentStreak: 12,
      longestStreak: 28,
    );

    const totals = TotalIbadahStats(
      totalCompleted: 320,
      totalPrayers: 150,
      totalQuranPages: 70,
      totalDhikrCount: 60,
      totalHabits: 40,
    );

    final overviewSummary = OverallProgressSummary(
      streak: overallStreak,
      totals: totals,
      todaySummary: todaySummary,
      thisWeekDays: [
        DayStatus(
          date: fixedToday,
          state: DayCompletionState.complete,
          completed: 4,
          total: 4,
        ),
      ],
      thisWeekIbadahProgress: const [
        salahProgress,
        quranProgress,
        dhikrProgress,
        habitsProgress,
      ],
    );

    const shareCardData = ShareCardData(
      periodLabel: 'This Week',
      salahText: '5 / 5',
      quranPagesText: '12',
      dhikrCountText: '320',
      habitsText: '3 / 3',
      currentStreak: 12,
      longestStreak: 28,
      earnedBadges: [],
      options: ShareOptions(),
    );

    const evaluator = BadgeEvaluator();
    final achievements = evaluator.evaluate(
      overallStreak: overallStreak,
      totals: totals,
      history: const [],
      salahStreak: 7,
      quranStreak: 5,
      dhikrStreak: 12,
    );

    test('Overview today percent equals Reports daily summary percent', () {
      expect(
        overviewSummary.todaySummary.completionPercent,
        todaySummary.completionPercent,
      );
      expect(overviewSummary.todayCompletionPercent.round(), 67);
      expect(todaySummary.completionPercent.round(), 67);
    });

    test('Current streak and Longest streak agree across Overview, Achievements, and Share Card', () {
      // Overview
      expect(overviewSummary.streak.currentStreak, 12);
      expect(overviewSummary.streak.longestStreak, 28);

      // Share Card
      expect(shareCardData.currentStreak, 12);
      expect(shareCardData.longestStreak, 28);

      // Achievements
      expect(achievements.streak.currentStreak, 12);
      expect(achievements.streak.longestStreak, 28);

      // Cross-equality
      expect(overviewSummary.streak.currentStreak, achievements.streak.currentStreak);
      expect(shareCardData.currentStreak, achievements.streak.currentStreak);
      expect(overviewSummary.streak.longestStreak, achievements.streak.longestStreak);
      expect(shareCardData.longestStreak, achievements.streak.longestStreak);
    });

    test('Ibadah items (Salah, Quran, Dhikr, Habits) match exactly between Overview and Share Card', () {
      // Salah
      expect(
        '${overviewSummary.thisWeekIbadahProgress[0].completed} / ${overviewSummary.thisWeekIbadahProgress[0].target}',
        shareCardData.salahText,
      );

      // Quran
      expect(
        '${overviewSummary.thisWeekIbadahProgress[1].completed}',
        shareCardData.quranPagesText,
      );

      // Dhikr
      expect(
        '${overviewSummary.thisWeekIbadahProgress[2].completed}',
        shareCardData.dhikrCountText,
      );

      // Habits
      expect(
        '${overviewSummary.thisWeekIbadahProgress[3].completed} / ${overviewSummary.thisWeekIbadahProgress[3].target}',
        shareCardData.habitsText,
      );
    });
  });
}
