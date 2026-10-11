import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/enums/habit_log_status.dart';
import 'habit_log_provider.dart';
import 'habit_provider.dart';

class HabitTodaySummary {
  final int totalHabits;
  final int completedCount;
  final int skippedCount;
  final int missedCount;
  final double completionRate;

  const HabitTodaySummary({
    this.totalHabits = 0,
    this.completedCount = 0,
    this.skippedCount = 0,
    this.missedCount = 0,
    this.completionRate = 0.0,
  });

  HabitTodaySummary copyWith({
    int? totalHabits,
    int? completedCount,
    int? skippedCount,
    int? missedCount,
    double? completionRate,
  }) {
    return HabitTodaySummary(
      totalHabits: totalHabits ?? this.totalHabits,
      completedCount: completedCount ?? this.completedCount,
      skippedCount: skippedCount ?? this.skippedCount,
      missedCount: missedCount ?? this.missedCount,
      completionRate: completionRate ?? this.completionRate,
    );
  }
}

final habitTodaySummaryProvider = Provider<HabitTodaySummary>((ref) {
  final habitsState = ref.watch(habitsListProvider);
  final todayLogsState = ref.watch(todayHabitLogsProvider);

  final activeHabits = habitsState.habits;
  final total = activeHabits.length;
  if (total == 0) return const HabitTodaySummary();

  int completed = 0;
  int skipped = 0;
  int missed = 0;

  for (final habit in activeHabits) {
    final log = todayLogsState.getLogForHabit(habit.id);
    if (log != null) {
      switch (log.status) {
        case HabitLogStatus.completed:
          completed++;
          break;
        case HabitLogStatus.skipped:
          skipped++;
          break;
        case HabitLogStatus.missed:
          missed++;
          break;
      }
    }
  }

  final rate = total > 0 ? (completed / total).clamp(0.0, 1.0) : 0.0;

  return HabitTodaySummary(
    totalHabits: total,
    completedCount: completed,
    skippedCount: skipped,
    missedCount: missed,
    completionRate: rate,
  );
});
