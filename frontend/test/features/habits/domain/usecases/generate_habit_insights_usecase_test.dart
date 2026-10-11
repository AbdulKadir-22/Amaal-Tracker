import 'package:amaal_tracker/features/habits/domain/entities/habit_entity.dart';
import 'package:amaal_tracker/features/habits/domain/entities/habit_log_entity.dart';
import 'package:amaal_tracker/features/habits/domain/enums/habit_frequency.dart';
import 'package:amaal_tracker/features/habits/domain/enums/habit_log_status.dart';
import 'package:amaal_tracker/features/habits/domain/models/habit_insight_type.dart';
import 'package:amaal_tracker/features/habits/domain/usecases/generate_habit_insights_usecase.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const usecase = GenerateHabitInsightsUsecase();

  final habit = HabitEntity(
    id: 'h-1',
    name: 'Quran',
    iconCodePoint: 100,
    colorValue: 0xFF123456,
    category: 'Spiritual',
    frequency: HabitFrequency.daily,
    createdAt: DateTime(2026, 1, 1),
    updatedAt: DateTime(2026, 1, 1),
  );

  test('returns empty insights when habits or logs are empty', () {
    final insights = usecase(
      habits: [],
      logs: [],
      referenceDate: DateTime(2026, 10, 11),
    );

    expect(insights, isEmpty);
  });

  test('generates streak and consistency insights when data exists', () {
    final refDate = DateTime(2026, 10, 11);
    final logs = [
      HabitLogEntity(
        id: '1',
        habitId: habit.id,
        date: DateTime(2026, 10, 11),
        status: HabitLogStatus.completed,
        timestamp: DateTime.now(),
      ),
      HabitLogEntity(
        id: '2',
        habitId: habit.id,
        date: DateTime(2026, 10, 10),
        status: HabitLogStatus.completed,
        timestamp: DateTime.now(),
      ),
      HabitLogEntity(
        id: '3',
        habitId: habit.id,
        date: DateTime(2026, 10, 9),
        status: HabitLogStatus.completed,
        timestamp: DateTime.now(),
      ),
    ];

    final insights = usecase(
      habits: [habit],
      logs: logs,
      referenceDate: refDate,
      isSingleHabit: true,
    );

    expect(insights, isNotEmpty);
    expect(insights.any((i) => i.type == HabitInsightType.streak), isTrue);
    expect(insights.any((i) => i.type == HabitInsightType.consistency), isTrue);
  });
}
