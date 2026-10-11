import '../entities/habit_entity.dart';
import '../entities/habit_log_entity.dart';
import '../enums/habit_log_status.dart';
import '../models/habit_heatmap_level.dart';

/// Calculates heatmap data for a given month range.
///
/// Returns a map of `DateTime` (normalized to year-month-day) to [HabitHeatmapLevel]:
/// - `none`: Future day, or before habit creation, or no scheduled habits.
/// - `partial`: Some but not all habits completed, or skipped.
/// - `completed`: All scheduled habits completed (or all skipped).
/// - `missed`: In the past and scheduled habits were missed / unlogged.
class CalculateHeatmapDataUsecase {
  const CalculateHeatmapDataUsecase();

  Map<DateTime, HabitHeatmapLevel> call({
    required List<HabitEntity> habits,
    required List<HabitLogEntity> logs,
    required DateTime monthStart,
    required DateTime monthEnd,
    DateTime? referenceDate,
    bool isSingleHabit = false,
  }) {
    final result = <DateTime, HabitHeatmapLevel>{};
    if (habits.isEmpty) return result;

    final now = referenceDate ?? DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    // Map logs by date -> habitId -> status
    final logsByDate = <DateTime, Map<String, HabitLogStatus>>{};
    for (final log in logs) {
      if (!habits.any((h) => h.id == log.habitId)) continue;
      final d = DateTime(log.date.year, log.date.month, log.date.day);
      logsByDate.putIfAbsent(d, () => {})[log.habitId] = log.status;
    }

    DateTime iter = DateTime(monthStart.year, monthStart.month, monthStart.day);
    final normalizedEnd = DateTime(monthEnd.year, monthEnd.month, monthEnd.day);

    while (!iter.isAfter(normalizedEnd)) {
      final currentDay = iter;

      // 1. Future days are always none
      if (currentDay.isAfter(today)) {
        result[currentDay] = HabitHeatmapLevel.none;
        iter = iter.add(const Duration(days: 1));
        continue;
      }

      // 2. Filter habits that were created on or before this day
      final createdHabits = habits.where((h) {
        final hCreated = DateTime(
          h.createdAt.year,
          h.createdAt.month,
          h.createdAt.day,
        );
        return !hCreated.isAfter(currentDay);
      }).toList();

      if (createdHabits.isEmpty) {
        result[currentDay] = HabitHeatmapLevel.none;
        iter = iter.add(const Duration(days: 1));
        continue;
      }

      final dayLogs = logsByDate[currentDay] ?? {};

      if (isSingleHabit) {
        final singleHabit = habits.first;
        final status = dayLogs[singleHabit.id];
        if (status == null) {
          result[currentDay] = currentDay.isBefore(today)
              ? HabitHeatmapLevel.missed
              : HabitHeatmapLevel.none;
        } else {
          switch (status) {
            case HabitLogStatus.completed:
              result[currentDay] = HabitHeatmapLevel.completed;
              break;
            case HabitLogStatus.skipped:
              result[currentDay] = HabitHeatmapLevel.partial;
              break;
            case HabitLogStatus.missed:
              result[currentDay] = HabitHeatmapLevel.missed;
              break;
          }
        }
      } else {
        // Multi-habit aggregate classification
        int completedCount = 0;
        int skippedCount = 0;
        int missedCount = 0;
        int unloggedCount = 0;

        for (final h in createdHabits) {
          final s = dayLogs[h.id];
          if (s == null) {
            unloggedCount++;
          } else if (s == HabitLogStatus.completed) {
            completedCount++;
          } else if (s == HabitLogStatus.skipped) {
            skippedCount++;
          } else if (s == HabitLogStatus.missed) {
            missedCount++;
          }
        }

        final totalHabits = createdHabits.length;
        if (completedCount == totalHabits) {
          result[currentDay] = HabitHeatmapLevel.completed;
        } else if (completedCount > 0 || skippedCount > 0) {
          result[currentDay] = HabitHeatmapLevel.partial;
        } else if (missedCount > 0 ||
            (currentDay.isBefore(today) && unloggedCount == totalHabits)) {
          result[currentDay] = HabitHeatmapLevel.missed;
        } else {
          result[currentDay] = HabitHeatmapLevel.none;
        }
      }

      iter = iter.add(const Duration(days: 1));
    }

    return result;
  }
}
