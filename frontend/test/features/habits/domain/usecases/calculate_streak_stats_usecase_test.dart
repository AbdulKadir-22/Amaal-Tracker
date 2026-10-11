import 'package:amaal_tracker/features/habits/domain/entities/habit_entity.dart';
import 'package:amaal_tracker/features/habits/domain/entities/habit_log_entity.dart';
import 'package:amaal_tracker/features/habits/domain/enums/habit_frequency.dart';
import 'package:amaal_tracker/features/habits/domain/enums/habit_log_status.dart';
import 'package:amaal_tracker/features/habits/domain/usecases/calculate_streak_stats_usecase.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const usecase = CalculateStreakStatsUsecase();

  final habit1 = HabitEntity(
    id: 'h-1',
    name: 'Quran',
    iconCodePoint: 100,
    colorValue: 0xFF123456,
    category: 'Spiritual',
    frequency: HabitFrequency.daily,
    createdAt: DateTime(2026, 1, 1),
    updatedAt: DateTime(2026, 1, 1),
  );

  final habit2 = HabitEntity(
    id: 'h-2',
    name: 'Gym',
    iconCodePoint: 101,
    colorValue: 0xFF654321,
    category: 'Health',
    frequency: HabitFrequency.daily,
    createdAt: DateTime(2026, 1, 1),
    updatedAt: DateTime(2026, 1, 1),
  );

  test('returns 0 stats when habits is empty', () {
    final stats = usecase(
      habits: [],
      logs: [],
      referenceDate: DateTime(2026, 10, 11),
    );

    expect(stats.currentStreak, 0);
    expect(stats.longestStreak, 0);
    expect(stats.totalDaysCompleted, 0);
    expect(stats.completionRate, 0);
  });

  test(
    'calculates current & longest streak, total days, and completion rate',
    () {
      final refDate = DateTime(2026, 10, 11);
      final logs = [
        // Today (11th) - Both completed
        HabitLogEntity(
          id: '1',
          habitId: habit1.id,
          date: DateTime(2026, 10, 11),
          status: HabitLogStatus.completed,
          timestamp: DateTime.now(),
        ),
        HabitLogEntity(
          id: '2',
          habitId: habit2.id,
          date: DateTime(2026, 10, 11),
          status: HabitLogStatus.completed,
          timestamp: DateTime.now(),
        ),
        // Yesterday (10th) - Both completed
        HabitLogEntity(
          id: '3',
          habitId: habit1.id,
          date: DateTime(2026, 10, 10),
          status: HabitLogStatus.completed,
          timestamp: DateTime.now(),
        ),
        HabitLogEntity(
          id: '4',
          habitId: habit2.id,
          date: DateTime(2026, 10, 10),
          status: HabitLogStatus.completed,
          timestamp: DateTime.now(),
        ),
      ];

      final stats = usecase(
        habits: [habit1, habit2],
        logs: logs,
        referenceDate: refDate,
      );

      expect(stats.currentStreak, 2);
      expect(stats.longestStreak, 2);
      expect(stats.totalDaysCompleted, 2);
      expect(stats.completionRate, greaterThan(0));
    },
  );

  test('skipped days preserve streak and missed days reset streak', () {
    final refDate = DateTime(2026, 10, 11);
    final logs = [
      // Today (11th) - habit1 completed, habit2 skipped -> preserved
      HabitLogEntity(
        id: '1',
        habitId: habit1.id,
        date: DateTime(2026, 10, 11),
        status: HabitLogStatus.completed,
        timestamp: DateTime.now(),
      ),
      HabitLogEntity(
        id: '2',
        habitId: habit2.id,
        date: DateTime(2026, 10, 11),
        status: HabitLogStatus.skipped,
        timestamp: DateTime.now(),
      ),
      // Yesterday (10th) - habit1 missed -> breaks streak
      HabitLogEntity(
        id: '3',
        habitId: habit1.id,
        date: DateTime(2026, 10, 10),
        status: HabitLogStatus.missed,
        timestamp: DateTime.now(),
      ),
      HabitLogEntity(
        id: '4',
        habitId: habit2.id,
        date: DateTime(2026, 10, 10),
        status: HabitLogStatus.completed,
        timestamp: DateTime.now(),
      ),
      // Oct 9th - both completed
      HabitLogEntity(
        id: '5',
        habitId: habit1.id,
        date: DateTime(2026, 10, 9),
        status: HabitLogStatus.completed,
        timestamp: DateTime.now(),
      ),
      HabitLogEntity(
        id: '6',
        habitId: habit2.id,
        date: DateTime(2026, 10, 9),
        status: HabitLogStatus.completed,
        timestamp: DateTime.now(),
      ),
    ];

    final stats = usecase(
      habits: [habit1, habit2],
      logs: logs,
      referenceDate: refDate,
    );

    // Current streak stops before Oct 10th
    expect(stats.currentStreak, 1);
  });
}
