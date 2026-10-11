import '../entities/habit_entity.dart';
import '../entities/habit_log_entity.dart';
import '../enums/habit_frequency.dart';
import '../enums/habit_log_status.dart';
import '../models/streak_stats.dart';

/// Calculates aggregated or per-habit streak metrics:
/// - Current streak
/// - Longest streak
/// - Total unique days with completion
/// - Total unique days tracked
/// - Completion rate (0-100)
///
/// **Streak Definition**:
/// Consecutive scheduled days ending today or yesterday where scheduled habits were
/// marked either [HabitLogStatus.completed] or [HabitLogStatus.skipped].
/// - [HabitLogStatus.skipped] does NOT break the streak.
/// - [HabitLogStatus.missed] breaks the streak.
/// - Unlogged past scheduled days break the streak.
/// - Future days do not count.
/// - If today has incomplete habits, the streak can still count up to yesterday without breaking.
/// - Completion Rate = round(completedScheduledOccurrences / totalScheduledOccurrences * 100),
///   capped at 0-100%, excluding future days.
class CalculateStreakStatsUsecase {
  const CalculateStreakStatsUsecase();

  StreakStats call({
    required List<HabitEntity> habits,
    required List<HabitLogEntity> logs,
    DateTime? referenceDate,
  }) {
    if (habits.isEmpty) {
      return const StreakStats();
    }

    final now = referenceDate ?? DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    // Filter relevant habits & determine earliest date
    DateTime earliestDate = today;
    for (final h in habits) {
      final hDate = DateTime(
        h.createdAt.year,
        h.createdAt.month,
        h.createdAt.day,
      );
      if (hDate.isBefore(earliestDate)) {
        earliestDate = hDate;
      }
    }
    for (final l in logs) {
      final lDate = DateTime(l.date.year, l.date.month, l.date.day);
      if (lDate.isBefore(earliestDate)) {
        earliestDate = lDate;
      }
    }

    // Map logs by normalized day -> habitId -> status
    final logsByDate = <DateTime, Map<String, HabitLogStatus>>{};
    final completedDays = <DateTime>{};

    for (final log in logs) {
      // Only include logs for the passed habits
      if (!habits.any((h) => h.id == log.habitId)) continue;

      final logDay = DateTime(log.date.year, log.date.month, log.date.day);
      logsByDate.putIfAbsent(logDay, () => {})[log.habitId] = log.status;

      if (log.status == HabitLogStatus.completed) {
        completedDays.add(logDay);
      }
    }

    // Determine if a specific day is scheduled for a habit
    bool isHabitScheduledForDay(HabitEntity habit, DateTime day) {
      final hStart = DateTime(
        habit.createdAt.year,
        habit.createdAt.month,
        habit.createdAt.day,
      );
      if (day.isBefore(hStart)) return false;

      switch (habit.frequency) {
        case HabitFrequency.daily:
          return true;
        case HabitFrequency.weekly:
          // In weekly, we check if there's a log on that day or if it's within scheduled weekly cadence
          final hasLog = logsByDate[day]?.containsKey(habit.id) ?? false;
          return hasLog;
        case HabitFrequency.custom:
          final hasLog = logsByDate[day]?.containsKey(habit.id) ?? false;
          return hasLog;
      }
    }

    // Check if a day was successful across all scheduled habits
    bool isDaySuccessful(DateTime day) {
      final habitMap = logsByDate[day];
      final scheduledHabits = habits
          .where((h) => isHabitScheduledForDay(h, day))
          .toList();

      if (scheduledHabits.isEmpty) {
        // If no habit was scheduled, we don't break streak if in the past
        return false;
      }

      if (habitMap == null) return false;

      for (final h in scheduledHabits) {
        final status = habitMap[h.id];
        if (status == null || status == HabitLogStatus.missed) {
          return false;
        }
      }
      return true;
    }

    // 1. Current Streak calculation (walking backwards from today or yesterday)
    int currentStreak = 0;
    DateTime checkDay = today;

    if (isDaySuccessful(today)) {
      currentStreak++;
      checkDay = today.subtract(const Duration(days: 1));
    } else {
      checkDay = today.subtract(const Duration(days: 1));
    }

    while (!checkDay.isBefore(earliestDate) && isDaySuccessful(checkDay)) {
      currentStreak++;
      checkDay = checkDay.subtract(const Duration(days: 1));
    }

    // 2. Longest Streak calculation
    int longestStreak = 0;
    int runningStreak = 0;
    DateTime iter = earliestDate;

    while (!iter.isAfter(today)) {
      if (isDaySuccessful(iter)) {
        runningStreak++;
        if (runningStreak > longestStreak) {
          longestStreak = runningStreak;
        }
      } else {
        final scheduled = habits.any((h) => isHabitScheduledForDay(h, iter));
        if (scheduled) {
          if (iter.isBefore(today) ||
              (logsByDate[iter] != null &&
                  logsByDate[iter]!.values.contains(HabitLogStatus.missed))) {
            runningStreak = 0;
          }
        }
      }
      iter = iter.add(const Duration(days: 1));
    }

    if (currentStreak > longestStreak) {
      longestStreak = currentStreak;
    }

    // 3. Total days completed (non-future days with at least 1 completed habit)
    final totalDaysCompleted = completedDays
        .where((d) => !d.isAfter(today))
        .length;

    // 4. Total days tracked (days from earliestDate to today)
    final totalDaysTracked = today.difference(earliestDate).inDays + 1;

    // 5. Completion Rate: completed scheduled tasks / total scheduled tasks
    int totalScheduled = 0;
    int totalCompleted = 0;

    DateTime rateIter = earliestDate;
    while (!rateIter.isAfter(today)) {
      for (final h in habits) {
        if (isHabitScheduledForDay(h, rateIter)) {
          totalScheduled++;
          final status = logsByDate[rateIter]?[h.id];
          if (status == HabitLogStatus.completed) {
            totalCompleted++;
          }
        }
      }
      rateIter = rateIter.add(const Duration(days: 1));
    }

    final completionRate = totalScheduled > 0
        ? ((totalCompleted / totalScheduled) * 100).round()
        : 0;

    return StreakStats(
      currentStreak: currentStreak,
      longestStreak: longestStreak,
      totalDaysCompleted: totalDaysCompleted,
      totalDaysTracked: totalDaysTracked > 0 ? totalDaysTracked : 1,
      completionRate: completionRate,
    );
  }
}
