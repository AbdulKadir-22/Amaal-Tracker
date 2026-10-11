import '../../domain/entities/habit_entity.dart';
import '../../domain/entities/habit_log_entity.dart';
import '../../domain/enums/habit_log_status.dart';

/// Usecase to calculate overall habit streak across active habits.
///
/// **Definition**:
/// Number of consecutive days (ending today or yesterday) where all active habits
/// for that day were marked either [HabitLogStatus.completed] or [HabitLogStatus.skipped].
/// Note: [HabitLogStatus.skipped] does not break the streak, but [HabitLogStatus.missed]
/// or unlogged days break the streak.
/// If today has incomplete habits, the streak can still count up to yesterday without breaking.
class CalculateOverallStreakUsecase {
  const CalculateOverallStreakUsecase();

  int call({
    required List<HabitEntity> activeHabits,
    required List<HabitLogEntity> logs,
    DateTime? referenceDate,
  }) {
    if (activeHabits.isEmpty) return 0;

    final now = referenceDate ?? DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    // Group logs by normalised date (DateTime(year, month, day))
    final logsByDate = <DateTime, Map<String, HabitLogStatus>>{};
    for (final log in logs) {
      final logDate = DateTime(log.date.year, log.date.month, log.date.day);
      logsByDate.putIfAbsent(logDate, () => {})[log.habitId] = log.status;
    }

    bool isDaySuccessful(DateTime day) {
      final habitMap = logsByDate[day];
      if (habitMap == null) return false;

      // Filter active habits that existed on or before this day
      final createdHabits = activeHabits.where((h) {
        final habitCreatedDay = DateTime(
          h.createdAt.year,
          h.createdAt.month,
          h.createdAt.day,
        );
        return !habitCreatedDay.isAfter(day);
      }).toList();

      final relevantHabits = createdHabits.isNotEmpty
          ? createdHabits
          : activeHabits;

      for (final habit in relevantHabits) {
        final status = habitMap[habit.id];
        if (status == null || status == HabitLogStatus.missed) {
          return false;
        }
      }
      return true;
    }

    int streak = 0;
    DateTime checkDay = today;

    // If today is completed/skipped, count today; otherwise start from yesterday
    if (isDaySuccessful(today)) {
      streak++;
      checkDay = today.subtract(const Duration(days: 1));
    } else {
      // Check if yesterday was successful
      checkDay = today.subtract(const Duration(days: 1));
    }

    // Walk backwards day by day
    while (isDaySuccessful(checkDay)) {
      streak++;
      checkDay = checkDay.subtract(const Duration(days: 1));
    }

    return streak;
  }
}
