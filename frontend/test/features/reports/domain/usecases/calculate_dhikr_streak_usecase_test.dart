import 'package:flutter_test/flutter_test.dart';
import 'package:amaal_tracker/features/reports/domain/usecases/calculate_dhikr_streak_usecase.dart';
import 'package:amaal_tracker/features/zikr/domain/entities/zikr_history_entity.dart';

ZikrHistoryEntity _makeZikr(DateTime timestamp, int count) {
  return ZikrHistoryEntity(
    id: 'test_${timestamp.millisecondsSinceEpoch}',
    zikrId: 'subhanallah',
    title: 'SubhanAllah',
    count: count,
    targetCount: 100,
    timestamp: timestamp,
    date: '${timestamp.year}-${timestamp.month.toString().padLeft(2, '0')}-${timestamp.day.toString().padLeft(2, '0')}',
  );
}

void main() {
  const useCase = CalculateDhikrStreakUseCase();
  final fixedToday = DateTime(2025, 5, 10, 12, 0);

  group('CalculateDhikrStreakUseCase Tests', () {
    test('returns 0 for empty history', () {
      final result = useCase(
        history: [],
        dailyGoal: 100,
        referenceDate: fixedToday,
      );
      expect(result.currentStreak, 0);
    });

    test('increments streak when today meets the goal', () {
      final history = [
        _makeZikr(DateTime(2025, 5, 10, 10, 0), 100), // Today
        _makeZikr(DateTime(2025, 5, 9, 10, 0), 120),  // Yesterday
        _makeZikr(DateTime(2025, 5, 8, 10, 0), 150),  // 2 days ago
      ];

      final result = useCase(
        history: history,
        dailyGoal: 100,
        referenceDate: fixedToday,
      );

      expect(result.currentStreak, 3);
      expect(result.hasMetGoalToday, isTrue);
    });

    test('does not break streak when today is not yet met (counts from yesterday)', () {
      final history = [
        _makeZikr(DateTime(2025, 5, 10, 9, 0), 20),   // Today (goal is 100, not yet met!)
        _makeZikr(DateTime(2025, 5, 9, 10, 0), 100),  // Yesterday
        _makeZikr(DateTime(2025, 5, 8, 10, 0), 150),  // 2 days ago
        _makeZikr(DateTime(2025, 5, 7, 10, 0), 200),  // 3 days ago
      ];

      final result = useCase(
        history: history,
        dailyGoal: 100,
        referenceDate: fixedToday,
      );

      // Streak is 3 (yesterday, 2 days ago, 3 days ago)
      expect(result.currentStreak, 3);
      expect(result.hasMetGoalToday, isFalse);
    });

    test('gap in past breaks the streak', () {
      final history = [
        _makeZikr(DateTime(2025, 5, 10, 10, 0), 100), // Today
        _makeZikr(DateTime(2025, 5, 9, 10, 0), 100),  // Yesterday
        _makeZikr(DateTime(2025, 5, 8, 10, 0), 50),   // Missed goal (needed 100)
        _makeZikr(DateTime(2025, 5, 7, 10, 0), 150),  // Met
      ];

      final result = useCase(
        history: history,
        dailyGoal: 100,
        referenceDate: fixedToday,
      );

      expect(result.currentStreak, 2);
    });

    test('when dailyGoal is 0 or not specified, any count > 0 qualifies', () {
      final history = [
        _makeZikr(DateTime(2025, 5, 10, 10, 0), 1),
        _makeZikr(DateTime(2025, 5, 9, 10, 0), 5),
        _makeZikr(DateTime(2025, 5, 8, 10, 0), 0), // 0 count breaks it
        _makeZikr(DateTime(2025, 5, 7, 10, 0), 10),
      ];

      final result = useCase(
        history: history,
        dailyGoal: 0,
        referenceDate: fixedToday,
      );

      expect(result.currentStreak, 2);
    });

    test('yesterday missing with today not met returns 0', () {
      final history = [
        _makeZikr(DateTime(2025, 5, 10, 10, 0), 0),
        _makeZikr(DateTime(2025, 5, 9, 10, 0), 0),
        _makeZikr(DateTime(2025, 5, 8, 10, 0), 100),
      ];

      final result = useCase(
        history: history,
        dailyGoal: 100,
        referenceDate: fixedToday,
      );

      expect(result.currentStreak, 0);
    });
  });
}
