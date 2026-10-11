import '../entities/habit_entity.dart';
import '../entities/habit_log_entity.dart';
import '../enums/habit_frequency.dart';
import '../enums/habit_log_status.dart';

class HabitStreakResult {
  final int currentStreak;
  final int longestStreak;

  const HabitStreakResult({
    required this.currentStreak,
    required this.longestStreak,
  });
}

/// Usecase to calculate per-habit current and longest streaks.
///
/// **Definition**:
/// Number of consecutive scheduled days where the habit was marked either
/// [HabitLogStatus.completed] or [HabitLogStatus.skipped].
/// Note:
/// - [HabitLogStatus.skipped] does NOT break the streak.
/// - [HabitLogStatus.missed] breaks the streak.
/// - Unlogged past scheduled days break the streak.
/// - Future days do NOT count.
/// - If today is in-progress / unlogged, the current streak counts unbroken from yesterday.
/// - [HabitFrequency.daily]: Every day is a scheduled day.
/// - [HabitFrequency.weekly] / [HabitFrequency.custom]: Only scheduled days count.
///   For weekly habits, we evaluate weekly periods / days where the habit was scheduled or logged.
class CalculateHabitStreakUsecase {
  const CalculateHabitStreakUsecase();

  HabitStreakResult call({
    required HabitEntity habit,
    required List<HabitLogEntity> logs,
    DateTime? referenceDate,
  }) {
    final now = referenceDate ?? DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final habitStart = DateTime(
      habit.createdAt.year,
      habit.createdAt.month,
      habit.createdAt.day,
    );

    // Filter logs for this specific habit
    final habitLogs = logs.where((l) => l.habitId == habit.id).toList();
    final statusByDate = <DateTime, HabitLogStatus>{};
    for (final log in habitLogs) {
      final d = DateTime(log.date.year, log.date.month, log.date.day);
      statusByDate[d] = log.status;
    }

    if (habit.frequency == HabitFrequency.daily) {
      return _calculateDailyStreaks(
        today: today,
        habitStart: habitStart,
        statusByDate: statusByDate,
      );
    } else {
      // For weekly or custom habits, evaluate on logged dates sorted chronologically
      return _calculateDiscreteStreaks(
        today: today,
        statusByDate: statusByDate,
      );
    }
  }

  HabitStreakResult _calculateDailyStreaks({
    required DateTime today,
    required DateTime habitStart,
    required Map<DateTime, HabitLogStatus> statusByDate,
  }) {
    bool isSuccess(DateTime d) {
      final s = statusByDate[d];
      return s == HabitLogStatus.completed || s == HabitLogStatus.skipped;
    }

    // 1. Current streak calculation
    int currentStreak = 0;
    DateTime checkDay = today;

    if (isSuccess(today)) {
      currentStreak++;
      checkDay = today.subtract(const Duration(days: 1));
    } else {
      // If today is not yet logged or in progress, check from yesterday
      checkDay = today.subtract(const Duration(days: 1));
    }

    while (!checkDay.isBefore(habitStart) && isSuccess(checkDay)) {
      currentStreak++;
      checkDay = checkDay.subtract(const Duration(days: 1));
    }

    // 2. Longest streak calculation across all recorded days from habitStart to today
    int longest = 0;
    int running = 0;

    // Iterate chronologically from habitStart up to today
    DateTime iter = habitStart;
    while (!iter.isAfter(today)) {
      if (isSuccess(iter)) {
        running++;
        if (running > longest) longest = running;
      } else {
        // Only break running streak if it's strictly before today or marked missed
        if (iter.isBefore(today) ||
            statusByDate[iter] == HabitLogStatus.missed) {
          running = 0;
        }
      }
      iter = iter.add(const Duration(days: 1));
    }

    if (currentStreak > longest) {
      longest = currentStreak;
    }

    return HabitStreakResult(
      currentStreak: currentStreak,
      longestStreak: longest,
    );
  }

  HabitStreakResult _calculateDiscreteStreaks({
    required DateTime today,
    required Map<DateTime, HabitLogStatus> statusByDate,
  }) {
    // Sort all dates with logs
    final sortedDates = statusByDate.keys.toList()..sort();
    if (sortedDates.isEmpty) {
      return const HabitStreakResult(currentStreak: 0, longestStreak: 0);
    }

    int longest = 0;
    int running = 0;

    for (final d in sortedDates) {
      final s = statusByDate[d];
      if (s == HabitLogStatus.completed || s == HabitLogStatus.skipped) {
        running++;
        if (running > longest) longest = running;
      } else {
        running = 0;
      }
    }

    // Check if recent log is recent enough (within last 7 days)
    int current = 0;
    for (int i = sortedDates.length - 1; i >= 0; i--) {
      final d = sortedDates[i];
      if (today.difference(d).inDays > 7 && current == 0) {
        break;
      }
      final s = statusByDate[d];
      if (s == HabitLogStatus.completed || s == HabitLogStatus.skipped) {
        current++;
      } else {
        break;
      }
    }

    if (current > longest) longest = current;

    return HabitStreakResult(currentStreak: current, longestStreak: longest);
  }
}
