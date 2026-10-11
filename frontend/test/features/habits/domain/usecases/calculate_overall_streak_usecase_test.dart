import 'package:amaal_tracker/features/habits/domain/entities/habit_entity.dart';
import 'package:amaal_tracker/features/habits/domain/entities/habit_log_entity.dart';
import 'package:amaal_tracker/features/habits/domain/enums/habit_frequency.dart';
import 'package:amaal_tracker/features/habits/domain/enums/habit_log_status.dart';
import 'package:amaal_tracker/features/habits/domain/usecases/calculate_overall_streak_usecase.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const usecase = CalculateOverallStreakUsecase();

  final habit1 = HabitEntity(
    id: 'h-1',
    name: 'Quran',
    iconCodePoint: 123,
    colorValue: 0xFF123456,
    category: 'Spiritual',
    frequency: HabitFrequency.daily,
    createdAt: DateTime(2026, 1, 1),
    updatedAt: DateTime(2026, 1, 1),
  );

  final habit2 = HabitEntity(
    id: 'h-2',
    name: 'Exercise',
    iconCodePoint: 456,
    colorValue: 0xFF654321,
    category: 'Health',
    frequency: HabitFrequency.daily,
    createdAt: DateTime(2026, 1, 1),
    updatedAt: DateTime(2026, 1, 1),
  );

  final activeHabits = [habit1, habit2];

  test('returns 0 when activeHabits is empty', () {
    final streak = usecase(
      activeHabits: [],
      logs: [],
      referenceDate: DateTime(2026, 10, 11),
    );
    expect(streak, 0);
  });

  test('consecutive completed days are counted in streak', () {
    final refDate = DateTime(2026, 10, 11);
    final day0 = DateTime(2026, 10, 11);
    final day1 = DateTime(2026, 10, 10);
    final day2 = DateTime(2026, 10, 9);

    final logs = [
      // Today (11th)
      HabitLogEntity(
        id: '1',
        habitId: 'h-1',
        date: day0,
        status: HabitLogStatus.completed,
        timestamp: DateTime.now(),
      ),
      HabitLogEntity(
        id: '2',
        habitId: 'h-2',
        date: day0,
        status: HabitLogStatus.completed,
        timestamp: DateTime.now(),
      ),
      // Yesterday (10th)
      HabitLogEntity(
        id: '3',
        habitId: 'h-1',
        date: day1,
        status: HabitLogStatus.completed,
        timestamp: DateTime.now(),
      ),
      HabitLogEntity(
        id: '4',
        habitId: 'h-2',
        date: day1,
        status: HabitLogStatus.completed,
        timestamp: DateTime.now(),
      ),
      // Day before (9th)
      HabitLogEntity(
        id: '5',
        habitId: 'h-1',
        date: day2,
        status: HabitLogStatus.completed,
        timestamp: DateTime.now(),
      ),
      HabitLogEntity(
        id: '6',
        habitId: 'h-2',
        date: day2,
        status: HabitLogStatus.completed,
        timestamp: DateTime.now(),
      ),
    ];

    final streak = usecase(
      activeHabits: activeHabits,
      logs: logs,
      referenceDate: refDate,
    );

    expect(streak, 3);
  });

  test('skipped days do not break streak', () {
    final refDate = DateTime(2026, 10, 11);
    final day0 = DateTime(2026, 10, 11);
    final day1 = DateTime(2026, 10, 10);

    final logs = [
      // Today (11th)
      HabitLogEntity(
        id: '1',
        habitId: 'h-1',
        date: day0,
        status: HabitLogStatus.completed,
        timestamp: DateTime.now(),
      ),
      HabitLogEntity(
        id: '2',
        habitId: 'h-2',
        date: day0,
        status: HabitLogStatus.skipped, // Skipped
        timestamp: DateTime.now(),
      ),
      // Yesterday (10th)
      HabitLogEntity(
        id: '3',
        habitId: 'h-1',
        date: day1,
        status: HabitLogStatus.completed,
        timestamp: DateTime.now(),
      ),
      HabitLogEntity(
        id: '4',
        habitId: 'h-2',
        date: day1,
        status: HabitLogStatus.completed,
        timestamp: DateTime.now(),
      ),
    ];

    final streak = usecase(
      activeHabits: activeHabits,
      logs: logs,
      referenceDate: refDate,
    );

    expect(streak, 2);
  });

  test('missed days break streak', () {
    final refDate = DateTime(2026, 10, 11);
    final day0 = DateTime(2026, 10, 11);
    final day1 = DateTime(2026, 10, 10);
    final day2 = DateTime(2026, 10, 9);

    final logs = [
      // Today (11th)
      HabitLogEntity(
        id: '1',
        habitId: 'h-1',
        date: day0,
        status: HabitLogStatus.completed,
        timestamp: DateTime.now(),
      ),
      HabitLogEntity(
        id: '2',
        habitId: 'h-2',
        date: day0,
        status: HabitLogStatus.completed,
        timestamp: DateTime.now(),
      ),
      // Yesterday (10th) was missed
      HabitLogEntity(
        id: '3',
        habitId: 'h-1',
        date: day1,
        status: HabitLogStatus.missed,
        timestamp: DateTime.now(),
      ),
      HabitLogEntity(
        id: '4',
        habitId: 'h-2',
        date: day1,
        status: HabitLogStatus.completed,
        timestamp: DateTime.now(),
      ),
      // Day before (9th)
      HabitLogEntity(
        id: '5',
        habitId: 'h-1',
        date: day2,
        status: HabitLogStatus.completed,
        timestamp: DateTime.now(),
      ),
      HabitLogEntity(
        id: '6',
        habitId: 'h-2',
        date: day2,
        status: HabitLogStatus.completed,
        timestamp: DateTime.now(),
      ),
    ];

    final streak = usecase(
      activeHabits: activeHabits,
      logs: logs,
      referenceDate: refDate,
    );

    // Only today counts because yesterday was missed
    expect(streak, 1);
  });

  test('if today is incomplete, streak counts from yesterday', () {
    final refDate = DateTime(2026, 10, 11);
    final day1 = DateTime(2026, 10, 10);
    final day2 = DateTime(2026, 10, 9);

    final logs = [
      // No logs for today (11th) yet
      // Yesterday (10th)
      HabitLogEntity(
        id: '1',
        habitId: 'h-1',
        date: day1,
        status: HabitLogStatus.completed,
        timestamp: DateTime.now(),
      ),
      HabitLogEntity(
        id: '2',
        habitId: 'h-2',
        date: day1,
        status: HabitLogStatus.completed,
        timestamp: DateTime.now(),
      ),
      // Day before (9th)
      HabitLogEntity(
        id: '3',
        habitId: 'h-1',
        date: day2,
        status: HabitLogStatus.completed,
        timestamp: DateTime.now(),
      ),
      HabitLogEntity(
        id: '4',
        habitId: 'h-2',
        date: day2,
        status: HabitLogStatus.completed,
        timestamp: DateTime.now(),
      ),
    ];

    final streak = usecase(
      activeHabits: activeHabits,
      logs: logs,
      referenceDate: refDate,
    );

    expect(streak, 2);
  });
}
