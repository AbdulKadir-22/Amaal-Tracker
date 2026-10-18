import 'package:flutter_test/flutter_test.dart';
import 'package:amaal_tracker/features/reports/data/reports_completion_policy.dart';
import 'package:amaal_tracker/features/reports/domain/models/daily_completion_stats.dart';
import 'package:amaal_tracker/features/reports/domain/usecases/calculate_overall_streak_usecase.dart';

void main() {
  const useCase = CalculateOverallStreakUseCase();
  final fixedToday = DateTime(2025, 5, 10);

  DailyCompletionStats createStats({
    required DateTime date,
    required int completed,
    int skipped = 0,
    int pending = 0,
    int missed = 0,
  }) {
    return DailyCompletionStats(
      date: date,
      completed: completed,
      skipped: skipped,
      pending: pending,
      missed: missed,
    );
  }

  group('CalculateOverallStreakUseCase', () {
    test('returns 0 for empty stats', () {
      final result = useCase(stats: [], referenceDate: fixedToday);
      expect(result.currentStreak, 0);
      expect(result.longestStreak, 0);
    });

    test('counts today when today is 100% completed', () {
      final stats = [
        createStats(
          date: fixedToday,
          completed: 6,
        ),
        createStats(
          date: fixedToday.subtract(const Duration(days: 1)),
          completed: 6,
        ),
      ];

      final result = useCase(stats: stats, referenceDate: fixedToday);
      expect(result.currentStreak, 2);
      expect(result.longestStreak, 2);
    });

    test('today unfinished does not break streak; counts up to yesterday', () {
      final stats = [
        // Today is partial (3 completed, 3 pending => 3/6 = 50%)
        createStats(
          date: fixedToday,
          completed: 3,
          pending: 3,
        ),
        // Yesterday was complete (6 completed)
        createStats(
          date: fixedToday.subtract(const Duration(days: 1)),
          completed: 6,
        ),
        // 2 days ago was complete (6 completed)
        createStats(
          date: fixedToday.subtract(const Duration(days: 2)),
          completed: 6,
        ),
      ];

      final result = useCase(stats: stats, referenceDate: fixedToday);
      expect(result.currentStreak, 2);
      expect(result.longestStreak, 2);
    });

    test('gap in history breaks the current streak', () {
      final stats = [
        // Today completed
        createStats(
          date: fixedToday,
          completed: 5,
        ),
        // Yesterday missing (unlogged)
        // 2 days ago completed
        createStats(
          date: fixedToday.subtract(const Duration(days: 2)),
          completed: 5,
        ),
      ];

      final result = useCase(stats: stats, referenceDate: fixedToday);
      expect(result.currentStreak, 1);
      expect(result.longestStreak, 1);
    });

    test('transparent day (all skipped) neither breaks nor extends streak', () {
      final stats = [
        // Today completed
        createStats(
          date: fixedToday,
          completed: 5,
        ),
        // Yesterday: transparent (all 5 prayers skipped e.g. period mode, countedTotal == 0)
        createStats(
          date: fixedToday.subtract(const Duration(days: 1)),
          completed: 0,
          skipped: 5,
        ),
        // 2 days ago: complete
        createStats(
          date: fixedToday.subtract(const Duration(days: 2)),
          completed: 5,
        ),
      ];

      final result = useCase(stats: stats, referenceDate: fixedToday);
      // 2 qualifying days (today and 2 days ago), yesterday skipped transparently
      expect(result.currentStreak, 2);
      expect(result.longestStreak, 2);
    });

    test('retains historical longest streak when current streak is shorter', () {
      // 4 days streak in the past, then missed day, now current streak is 1
      final stats = [
        // Today complete
        createStats(
          date: fixedToday,
          completed: 5,
        ),
        // Yesterday missed (0 completed, 5 missed)
        createStats(
          date: fixedToday.subtract(const Duration(days: 1)),
          completed: 0,
          missed: 5,
        ),
        // Past run of 4 complete days
        createStats(
          date: fixedToday.subtract(const Duration(days: 2)),
          completed: 5,
        ),
        createStats(
          date: fixedToday.subtract(const Duration(days: 3)),
          completed: 5,
        ),
        createStats(
          date: fixedToday.subtract(const Duration(days: 4)),
          completed: 5,
        ),
        createStats(
          date: fixedToday.subtract(const Duration(days: 5)),
          completed: 5,
        ),
      ];

      final result = useCase(stats: stats, referenceDate: fixedToday);
      expect(result.currentStreak, 1);
      expect(result.longestStreak, 4);
    });

    test('handles year boundary smoothly', () {
      final newYearDate = DateTime(2025, 1, 2);
      final stats = [
        createStats(date: DateTime(2025, 1, 2), completed: 5),
        createStats(date: DateTime(2025, 1, 1), completed: 5),
        createStats(date: DateTime(2024, 12, 31), completed: 5),
        createStats(date: DateTime(2024, 12, 30), completed: 5),
      ];

      final result = useCase(stats: stats, referenceDate: newYearDate);
      expect(result.currentStreak, 4);
      expect(result.longestStreak, 4);
    });

    test('respects custom qualifying threshold', () {
      final stats = [
        // Today 80% (4 completed, 1 missed => 4/5)
        createStats(date: fixedToday, completed: 4, missed: 1),
      ];

      // At default 100%, 80% does not qualify
      final defaultResult = useCase(
        stats: stats,
        referenceDate: fixedToday,
        qualifyingThreshold: ReportsCompletionPolicy.qualifyingDayThresholdPercent,
      );
      expect(defaultResult.currentStreak, 0);

      // At 80% threshold, it qualifies
      final customResult = useCase(
        stats: stats,
        referenceDate: fixedToday,
        qualifyingThreshold: 80.0,
      );
      expect(customResult.currentStreak, 1);
    });
  });
}
