import 'package:flutter/foundation.dart';
import '../../../zikr/domain/entities/zikr_history_entity.dart';

/// Result of dhikr streak calculation.
@immutable
class DhikrStreakResult {
  final int currentStreak;
  final int longestStreak;
  final bool hasMetGoalToday;

  const DhikrStreakResult({
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.hasMetGoalToday = false,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DhikrStreakResult &&
          runtimeType == other.runtimeType &&
          currentStreak == other.currentStreak &&
          longestStreak == other.longestStreak &&
          hasMetGoalToday == other.hasMetGoalToday;

  @override
  int get hashCode =>
      currentStreak.hashCode ^ longestStreak.hashCode ^ hasMetGoalToday.hashCode;
}

/// Pure domain use case calculating current and longest dhikr streaks.
///
/// Streak Evaluation Rule:
/// - A day qualifies when the sum of dhikr counts on that calendar day is >= [dailyGoal] (if [dailyGoal] > 0)
///   or > 0 (if [dailyGoal] <= 0).
/// - Current streak counts consecutive qualifying days ending on [today].
/// - If [today] is not yet met, the streak continues counting backwards from [yesterday]
///   (the user still has the remainder of today to complete their goal without breaking their streak).
/// - If neither today nor yesterday meets the goal, current streak resets to 0.
class CalculateDhikrStreakUseCase {
  const CalculateDhikrStreakUseCase();

  DhikrStreakResult call({
    required List<ZikrHistoryEntity> history,
    required int dailyGoal,
    DateTime? referenceDate,
  }) {
    if (history.isEmpty) {
      return const DhikrStreakResult();
    }

    final now = referenceDate ?? DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));

    // Aggregate counts by normalized calendar date
    final countsByDate = <DateTime, int>{};
    for (final h in history) {
      final d = DateTime(h.timestamp.year, h.timestamp.month, h.timestamp.day);
      countsByDate[d] = (countsByDate[d] ?? 0) + h.count;
    }

    bool isDayMet(DateTime date) {
      final count = countsByDate[date] ?? 0;
      if (dailyGoal > 0) {
        return count >= dailyGoal;
      }
      return count > 0;
    }

    final hasMetToday = isDayMet(today);

    // Current streak walk backwards from today or yesterday
    int currentStreak = 0;
    DateTime checkDay = hasMetToday ? today : yesterday;

    while (isDayMet(checkDay)) {
      currentStreak++;
      checkDay = checkDay.subtract(const Duration(days: 1));
    }

    // Longest streak calculation across all qualifying dates
    final qualifyingDates = countsByDate.keys.where(isDayMet).toList()..sort();
    int longestStreak = 0;
    int runningStreak = 0;
    DateTime? prevDate;

    for (final d in qualifyingDates) {
      if (prevDate == null) {
        runningStreak = 1;
      } else {
        final diffInDays = d.difference(prevDate).inDays;
        if (diffInDays == 1) {
          runningStreak++;
        } else if (diffInDays > 1) {
          runningStreak = 1;
        }
      }
      if (runningStreak > longestStreak) {
        longestStreak = runningStreak;
      }
      prevDate = d;
    }

    if (currentStreak > longestStreak) {
      longestStreak = currentStreak;
    }

    return DhikrStreakResult(
      currentStreak: currentStreak,
      longestStreak: longestStreak,
      hasMetGoalToday: hasMetToday,
    );
  }
}
