import 'package:flutter_test/flutter_test.dart';
import 'package:amaal_tracker/features/reports/domain/models/badge_category.dart';
import 'package:amaal_tracker/features/reports/domain/models/daily_completion_stats.dart';
import 'package:amaal_tracker/features/reports/domain/models/ibadah_progress.dart';
import 'package:amaal_tracker/features/reports/domain/models/overall_streak_result.dart';
import 'package:amaal_tracker/features/reports/domain/models/total_ibadah_stats.dart';
import 'package:amaal_tracker/features/reports/domain/services/badge_evaluator.dart';

void main() {
  const evaluator = BadgeEvaluator();
  final fixedToday = DateTime(2025, 5, 10);

  group('BadgeEvaluator', () {
    test('evaluates locked badges when user has zero activity', () {
      final data = evaluator.evaluate(
        overallStreak: const OverallStreakResult(),
        totals: const TotalIbadahStats(),
        history: [],
        referenceDate: fixedToday,
      );

      expect(data.streak.currentStreak, 0);
      expect(data.streak.longestStreak, 0);
      expect(data.earnedBadgeCount, 0);
      for (final b in data.badges) {
        expect(b.isEarned, isFalse);
        expect(b.progressRatio, 0.0);
        expect(b.earnedAt, isNull);
      }
    });

    test('unlocks overall streak badge when streak meets threshold and derives earned date', () {
      final history = [
        DailyCompletionStats(
          date: fixedToday.subtract(const Duration(days: 6)),
          completed: 5,
        ),
        DailyCompletionStats(
          date: fixedToday.subtract(const Duration(days: 5)),
          completed: 5,
        ),
        DailyCompletionStats(
          date: fixedToday.subtract(const Duration(days: 4)),
          completed: 5,
        ),
        DailyCompletionStats(
          date: fixedToday.subtract(const Duration(days: 3)),
          completed: 5,
        ),
        DailyCompletionStats(
          date: fixedToday.subtract(const Duration(days: 2)),
          completed: 5,
        ),
        DailyCompletionStats(
          date: fixedToday.subtract(const Duration(days: 1)),
          completed: 5,
        ),
        DailyCompletionStats(
          date: fixedToday,
          completed: 5,
        ),
      ];

      final data = evaluator.evaluate(
        overallStreak: const OverallStreakResult(currentStreak: 7, longestStreak: 7),
        totals: const TotalIbadahStats(),
        history: history,
        referenceDate: fixedToday,
      );

      final streak7Badge = data.badges.firstWhere((b) => b.definition.id == 'streak_7');
      expect(streak7Badge.isEarned, isTrue);
      expect(streak7Badge.progressRatio, 1.0);
      expect(streak7Badge.earnedAt, equals(fixedToday));
    });

    test('unlocks cumulative Quran badge when total reaches threshold', () {
      final history = [
        DailyCompletionStats(
          date: DateTime(2025, 5, 1),
          completed: 5,
          byType: {
            IbadahType.quran: const IbadahProgress(
              type: IbadahType.quran,
              completed: 25,
              target: 20,
              unit: IbadahUnit.pages,
            ),
          },
        ),
        DailyCompletionStats(
          date: DateTime(2025, 5, 2),
          completed: 5,
          byType: {
            IbadahType.quran: const IbadahProgress(
              type: IbadahType.quran,
              completed: 30,
              target: 20,
              unit: IbadahUnit.pages,
            ),
          },
        ),
      ];

      final data = evaluator.evaluate(
        overallStreak: const OverallStreakResult(),
        totals: const TotalIbadahStats(totalQuranPages: 55),
        history: history,
        referenceDate: fixedToday,
      );

      final quran50Badge = data.badges.firstWhere((b) => b.definition.id == 'quran_pages_50');
      expect(quran50Badge.isEarned, isTrue);
      expect(quran50Badge.earnedAt, equals(DateTime(2025, 5, 2)));
    });

    test('milestones are sorted: completed newest first, then in-progress closest to completion', () {
      final history = [
        DailyCompletionStats(
          date: DateTime(2025, 4, 28),
          completed: 5,
        ),
        DailyCompletionStats(
          date: DateTime(2025, 5, 2),
          completed: 5,
          byType: {
            IbadahType.quran: const IbadahProgress(
              type: IbadahType.quran,
              completed: 50,
              target: 20,
              unit: IbadahUnit.pages,
            ),
          },
        ),
      ];

      final data = evaluator.evaluate(
        overallStreak: const OverallStreakResult(currentStreak: 7, longestStreak: 7),
        totals: const TotalIbadahStats(totalQuranPages: 50, totalDhikrCount: 400),
        history: history,
        salahStreak: 7,
        dhikrStreak: 12,
        referenceDate: fixedToday,
      );

      // Verify completed milestones come before in-progress milestones
      final completed = data.milestones.where((m) => m.isCompleted).toList();
      final inProgress = data.milestones.where((m) => !m.isCompleted).toList();

      expect(data.milestones.sublist(0, completed.length), equals(completed));
      expect(data.milestones.sublist(completed.length), equals(inProgress));

      // In-progress milestones are ordered by highest progress ratio
      for (int i = 0; i < inProgress.length - 1; i++) {
        expect(inProgress[i].progressRatio >= inProgress[i + 1].progressRatio, isTrue);
      }
    });

    test('category filter correctly filters badges', () {
      final data = evaluator.evaluate(
        overallStreak: const OverallStreakResult(),
        totals: const TotalIbadahStats(),
        history: [],
        referenceDate: fixedToday,
        selectedCategory: BadgeCategory.quran,
      );

      for (final b in data.filteredBadges) {
        expect(b.definition.category, equals(BadgeCategory.quran));
      }
    });
  });
}
