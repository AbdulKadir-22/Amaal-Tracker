import 'package:amaal_tracker/features/habits/domain/entities/habit_entity.dart';
import 'package:amaal_tracker/features/habits/domain/entities/habit_log_entity.dart';
import 'package:amaal_tracker/features/habits/domain/enums/habit_frequency.dart';
import 'package:amaal_tracker/features/habits/domain/enums/habit_log_status.dart';
import 'package:amaal_tracker/features/habits/domain/models/habit_heatmap_level.dart';
import 'package:amaal_tracker/features/habits/domain/usecases/calculate_heatmap_data_usecase.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const usecase = CalculateHeatmapDataUsecase();

  final habit = HabitEntity(
    id: 'h-1',
    name: 'Fajr',
    iconCodePoint: 100,
    colorValue: 0xFF123456,
    category: 'Salah',
    frequency: HabitFrequency.daily,
    createdAt: DateTime(2026, 5, 1),
    updatedAt: DateTime(2026, 5, 1),
  );

  test('classifies completed, partial, missed and future days correctly', () {
    final refDate = DateTime(2026, 5, 15);
    final monthStart = DateTime(2026, 5, 1);
    final monthEnd = DateTime(2026, 5, 31);

    final logs = [
      // May 10th - completed
      HabitLogEntity(
        id: '1',
        habitId: habit.id,
        date: DateTime(2026, 5, 10),
        status: HabitLogStatus.completed,
        timestamp: DateTime.now(),
      ),
      // May 11th - skipped -> partial
      HabitLogEntity(
        id: '2',
        habitId: habit.id,
        date: DateTime(2026, 5, 11),
        status: HabitLogStatus.skipped,
        timestamp: DateTime.now(),
      ),
      // May 12th - missed
      HabitLogEntity(
        id: '3',
        habitId: habit.id,
        date: DateTime(2026, 5, 12),
        status: HabitLogStatus.missed,
        timestamp: DateTime.now(),
      ),
    ];

    final heatmap = usecase(
      habits: [habit],
      logs: logs,
      monthStart: monthStart,
      monthEnd: monthEnd,
      referenceDate: refDate,
      isSingleHabit: true,
    );

    expect(heatmap[DateTime(2026, 5, 10)], HabitHeatmapLevel.completed);
    expect(heatmap[DateTime(2026, 5, 11)], HabitHeatmapLevel.partial);
    expect(heatmap[DateTime(2026, 5, 12)], HabitHeatmapLevel.missed);
    // May 20th is future relative to refDate -> none
    expect(heatmap[DateTime(2026, 5, 20)], HabitHeatmapLevel.none);
  });
}
