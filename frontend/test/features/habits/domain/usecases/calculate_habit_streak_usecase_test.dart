import 'package:amaal_tracker/features/habits/domain/entities/habit_entity.dart';
import 'package:amaal_tracker/features/habits/domain/entities/habit_log_entity.dart';
import 'package:amaal_tracker/features/habits/domain/enums/habit_frequency.dart';
import 'package:amaal_tracker/features/habits/domain/enums/habit_log_status.dart';
import 'package:amaal_tracker/features/habits/domain/usecases/calculate_habit_streak_usecase.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const usecase = CalculateHabitStreakUsecase();

  final dailyHabit = HabitEntity(
    id: 'habit-1',
    name: 'Quran Recitation',
    iconCodePoint: 1234,
    colorValue: 0xFF123456,
    category: 'Spiritual',
    frequency: HabitFrequency.daily,
    createdAt: DateTime(2026, 1, 1),
    updatedAt: DateTime(2026, 1, 1),
  );

  final weeklyHabit = HabitEntity(
    id: 'habit-2',
    name: 'Weekly Fasting',
    iconCodePoint: 5678,
    colorValue: 0xFF654321,
    category: 'Spiritual',
    frequency: HabitFrequency.weekly,
    createdAt: DateTime(2026, 1, 1),
    updatedAt: DateTime(2026, 1, 1),
  );

  group('CalculateHabitStreakUsecase - Daily Habits', () {
    test('returns 0 when no logs exist', () {
      final result = usecase(
        habit: dailyHabit,
        logs: [],
        referenceDate: DateTime(2026, 10, 11),
      );

      expect(result.currentStreak, 0);
      expect(result.longestStreak, 0);
    });

    test('calculates streak when today and preceding days are completed', () {
      final refDate = DateTime(2026, 10, 11);
      final logs = [
        HabitLogEntity(
          id: '1',
          habitId: dailyHabit.id,
          date: DateTime(2026, 10, 11),
          status: HabitLogStatus.completed,
          timestamp: DateTime.now(),
        ),
        HabitLogEntity(
          id: '2',
          habitId: dailyHabit.id,
          date: DateTime(2026, 10, 10),
          status: HabitLogStatus.completed,
          timestamp: DateTime.now(),
        ),
        HabitLogEntity(
          id: '3',
          habitId: dailyHabit.id,
          date: DateTime(2026, 10, 9),
          status: HabitLogStatus.completed,
          timestamp: DateTime.now(),
        ),
      ];

      final result = usecase(
        habit: dailyHabit,
        logs: logs,
        referenceDate: refDate,
      );

      expect(result.currentStreak, 3);
      expect(result.longestStreak, 3);
    });

    test('skipped days preserve streak', () {
      final refDate = DateTime(2026, 10, 11);
      final logs = [
        HabitLogEntity(
          id: '1',
          habitId: dailyHabit.id,
          date: DateTime(2026, 10, 11),
          status: HabitLogStatus.completed,
          timestamp: DateTime.now(),
        ),
        HabitLogEntity(
          id: '2',
          habitId: dailyHabit.id,
          date: DateTime(2026, 10, 10),
          status: HabitLogStatus.skipped,
          timestamp: DateTime.now(),
        ),
        HabitLogEntity(
          id: '3',
          habitId: dailyHabit.id,
          date: DateTime(2026, 10, 9),
          status: HabitLogStatus.completed,
          timestamp: DateTime.now(),
        ),
      ];

      final result = usecase(
        habit: dailyHabit,
        logs: logs,
        referenceDate: refDate,
      );

      expect(result.currentStreak, 3);
      expect(result.longestStreak, 3);
    });

    test('missed day breaks streak', () {
      final refDate = DateTime(2026, 10, 11);
      final logs = [
        HabitLogEntity(
          id: '1',
          habitId: dailyHabit.id,
          date: DateTime(2026, 10, 11),
          status: HabitLogStatus.completed,
          timestamp: DateTime.now(),
        ),
        HabitLogEntity(
          id: '2',
          habitId: dailyHabit.id,
          date: DateTime(2026, 10, 10),
          status: HabitLogStatus.missed,
          timestamp: DateTime.now(),
        ),
        HabitLogEntity(
          id: '3',
          habitId: dailyHabit.id,
          date: DateTime(2026, 10, 9),
          status: HabitLogStatus.completed,
          timestamp: DateTime.now(),
        ),
        HabitLogEntity(
          id: '4',
          habitId: dailyHabit.id,
          date: DateTime(2026, 10, 8),
          status: HabitLogStatus.completed,
          timestamp: DateTime.now(),
        ),
      ];

      final result = usecase(
        habit: dailyHabit,
        logs: logs,
        referenceDate: refDate,
      );

      // Only today counts
      expect(result.currentStreak, 1);
      // Longest streak was Oct 8 & 9 = 2
      expect(result.longestStreak, 2);
    });

    test('in-progress today continues streak from yesterday', () {
      final refDate = DateTime(2026, 10, 11);
      final logs = [
        // No log for Oct 11 yet
        HabitLogEntity(
          id: '2',
          habitId: dailyHabit.id,
          date: DateTime(2026, 10, 10),
          status: HabitLogStatus.completed,
          timestamp: DateTime.now(),
        ),
        HabitLogEntity(
          id: '3',
          habitId: dailyHabit.id,
          date: DateTime(2026, 10, 9),
          status: HabitLogStatus.completed,
          timestamp: DateTime.now(),
        ),
      ];

      final result = usecase(
        habit: dailyHabit,
        logs: logs,
        referenceDate: refDate,
      );

      expect(result.currentStreak, 2);
      expect(result.longestStreak, 2);
    });
  });

  group('CalculateHabitStreakUsecase - Discrete / Weekly Habits', () {
    test('calculates discrete streaks correctly', () {
      final refDate = DateTime(2026, 10, 11);
      final logs = [
        HabitLogEntity(
          id: '1',
          habitId: weeklyHabit.id,
          date: DateTime(2026, 10, 8),
          status: HabitLogStatus.completed,
          timestamp: DateTime.now(),
        ),
        HabitLogEntity(
          id: '2',
          habitId: weeklyHabit.id,
          date: DateTime(2026, 10, 1),
          status: HabitLogStatus.completed,
          timestamp: DateTime.now(),
        ),
      ];

      final result = usecase(
        habit: weeklyHabit,
        logs: logs,
        referenceDate: refDate,
      );

      expect(result.currentStreak, 2);
      expect(result.longestStreak, 2);
    });
  });
}
