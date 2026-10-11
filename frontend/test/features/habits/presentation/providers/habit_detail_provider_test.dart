import 'package:amaal_tracker/features/habits/domain/entities/habit_entity.dart';
import 'package:amaal_tracker/features/habits/domain/entities/habit_log_entity.dart';
import 'package:amaal_tracker/features/habits/domain/enums/habit_frequency.dart';
import 'package:amaal_tracker/features/habits/domain/enums/habit_log_status.dart';
import 'package:amaal_tracker/features/habits/domain/repositories/habit_repository.dart';
import 'package:amaal_tracker/features/habits/presentation/providers/habit_detail_provider.dart';
import 'package:amaal_tracker/features/habits/presentation/providers/habit_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class MockHabitRepository implements HabitRepository {
  final Map<String, HabitEntity> habits = {};
  final List<HabitLogEntity> logs = [];

  @override
  Future<void> createHabit(HabitEntity habit) async {
    habits[habit.id] = habit;
  }

  @override
  Future<void> updateHabit(HabitEntity habit) async {
    habits[habit.id] = habit;
  }

  @override
  Future<HabitEntity?> getHabitById(String id) async => habits[id];

  @override
  Future<List<HabitEntity>> getActiveHabits() async =>
      habits.values.where((h) => !h.isArchived).toList();

  @override
  Future<List<HabitEntity>> getAllHabits() async => habits.values.toList();

  @override
  Future<void> archiveHabit(String id) async {
    final h = habits[id];
    if (h != null) habits[id] = h.copyWith(isArchived: true);
  }

  @override
  Future<void> unarchiveHabit(String id) async {
    final h = habits[id];
    if (h != null) habits[id] = h.copyWith(isArchived: false);
  }

  @override
  Future<void> deleteHabit(String id) async {
    habits.remove(id);
    logs.removeWhere((l) => l.habitId == id);
  }

  @override
  Future<void> logHabit(HabitLogEntity log) async {
    logs.removeWhere(
      (l) =>
          l.habitId == log.habitId &&
          l.date.year == log.date.year &&
          l.date.month == log.date.month &&
          l.date.day == log.date.day,
    );
    logs.add(log);
  }

  @override
  Future<void> unlogHabit(String habitId, DateTime date) async {
    logs.removeWhere(
      (l) =>
          l.habitId == habitId &&
          l.date.year == date.year &&
          l.date.month == date.month &&
          l.date.day == date.day,
    );
  }

  @override
  Future<HabitLogEntity?> getLogForHabitAndDate(
    String habitId,
    DateTime date,
  ) async {
    try {
      return logs.firstWhere(
        (l) =>
            l.habitId == habitId &&
            l.date.year == date.year &&
            l.date.month == date.month &&
            l.date.day == date.day,
      );
    } catch (_) {
      return null;
    }
  }

  @override
  Future<List<HabitLogEntity>> getLogsForDateRange(
    DateTime start,
    DateTime end,
  ) async => logs
      .where((l) => !l.date.isBefore(start) && !l.date.isAfter(end))
      .toList();

  @override
  Future<List<HabitLogEntity>> getLogsForHabit(String habitId) async =>
      logs.where((l) => l.habitId == habitId).toList();
}

void main() {
  late MockHabitRepository mockRepo;
  late ProviderContainer container;

  final testHabit = HabitEntity(
    id: 'test-habit-1',
    name: 'Fajr at Mosque',
    iconCodePoint: 100,
    colorValue: 0xFF0D5D56,
    category: 'Salah',
    frequency: HabitFrequency.daily,
    createdAt: DateTime(2026, 1, 1),
    updatedAt: DateTime(2026, 1, 1),
    reminderTime: DateTime(2026, 1, 1, 5, 0),
    reminderEnabled: true,
  );

  setUp(() {
    mockRepo = MockHabitRepository();
    mockRepo.habits[testHabit.id] = testHabit;

    container = ProviderContainer(
      overrides: [habitRepositoryProvider.overrideWithValue(mockRepo)],
    );
  });

  tearDown(() {
    container.dispose();
  });

  test('loads habit details, streaks and weekly stats', () async {
    final now = DateTime.now();
    mockRepo.logs.add(
      HabitLogEntity(
        id: 'log-1',
        habitId: testHabit.id,
        date: now,
        status: HabitLogStatus.completed,
        timestamp: now,
      ),
    );
    mockRepo.logs.add(
      HabitLogEntity(
        id: 'log-2',
        habitId: testHabit.id,
        date: now.subtract(const Duration(days: 1)),
        status: HabitLogStatus.completed,
        timestamp: now,
      ),
    );

    final notifier = container.read(habitDetailProvider(testHabit.id).notifier);
    await notifier.load(testHabit.id);

    final state = container.read(habitDetailProvider(testHabit.id));
    expect(state.habit?.name, 'Fajr at Mosque');
    expect(state.isArchived, false);
    expect(state.currentStreak, greaterThanOrEqualTo(2));
    expect(state.weeklyCompleted, greaterThanOrEqualTo(1));
  });

  test('archives and unarchives habit successfully', () async {
    final notifier = container.read(habitDetailProvider(testHabit.id).notifier);
    await notifier.load(testHabit.id);

    await notifier.archiveHabit();
    expect(container.read(habitDetailProvider(testHabit.id)).isArchived, true);
    expect(mockRepo.habits[testHabit.id]?.isArchived, true);

    await notifier.unarchiveHabit();
    expect(container.read(habitDetailProvider(testHabit.id)).isArchived, false);
    expect(mockRepo.habits[testHabit.id]?.isArchived, false);
  });

  test('toggles reminder enabled and sets reminder time', () async {
    final notifier = container.read(habitDetailProvider(testHabit.id).notifier);
    await notifier.load(testHabit.id);

    await notifier.setReminderEnabled(false);
    expect(
      container.read(habitDetailProvider(testHabit.id)).habit?.reminderEnabled,
      false,
    );
    expect(mockRepo.habits[testHabit.id]?.reminderEnabled, false);

    final newTime = DateTime(2026, 1, 1, 6, 30);
    await notifier.setReminderTime(newTime);
    expect(
      container.read(habitDetailProvider(testHabit.id)).habit?.reminderTime,
      newTime,
    );
    expect(mockRepo.habits[testHabit.id]?.reminderTime, newTime);
  });

  test('deletes habit removes it from repository', () async {
    final notifier = container.read(habitDetailProvider(testHabit.id).notifier);
    await notifier.load(testHabit.id);

    await notifier.deleteHabit();
    expect(mockRepo.habits.containsKey(testHabit.id), false);
  });
}
