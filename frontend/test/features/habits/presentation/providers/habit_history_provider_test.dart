import 'package:amaal_tracker/features/habits/domain/entities/habit_entity.dart';
import 'package:amaal_tracker/features/habits/domain/entities/habit_log_entity.dart';
import 'package:amaal_tracker/features/habits/domain/enums/habit_frequency.dart';
import 'package:amaal_tracker/features/habits/domain/enums/habit_log_status.dart';
import 'package:amaal_tracker/features/habits/domain/repositories/habit_repository.dart';
import 'package:amaal_tracker/features/habits/presentation/providers/habit_history_provider.dart';
import 'package:amaal_tracker/features/habits/presentation/providers/habit_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class MockHabitHistoryRepository implements HabitRepository {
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
  late MockHabitHistoryRepository mockRepo;
  late ProviderContainer container;

  final testHabit = HabitEntity(
    id: 'habit-hist-1',
    name: 'Evening Adhkar',
    iconCodePoint: 200,
    colorValue: 0xFF2A9D8F,
    category: 'Zikr',
    frequency: HabitFrequency.daily,
    createdAt: DateTime(2025, 1, 1),
    updatedAt: DateTime(2025, 1, 1),
  );

  setUp(() {
    mockRepo = MockHabitHistoryRepository();
    mockRepo.habits[testHabit.id] = testHabit;

    container = ProviderContainer(
      overrides: [habitRepositoryProvider.overrideWithValue(mockRepo)],
    );
  });

  tearDown(() {
    container.dispose();
  });

  test('loads selected month history, summaries and recent activity', () async {
    final may2025 = DateTime(2025, 5, 1);
    mockRepo.logs.addAll([
      HabitLogEntity(
        id: 'log-1',
        habitId: testHabit.id,
        date: DateTime(2025, 5, 10),
        status: HabitLogStatus.completed,
        timestamp: DateTime(2025, 5, 10, 18, 0),
      ),
      HabitLogEntity(
        id: 'log-2',
        habitId: testHabit.id,
        date: DateTime(2025, 5, 11),
        status: HabitLogStatus.missed,
        timestamp: DateTime(2025, 5, 11, 18, 0),
      ),
      HabitLogEntity(
        id: 'log-3',
        habitId: testHabit.id,
        date: DateTime(2025, 5, 12),
        status: HabitLogStatus.skipped,
        timestamp: DateTime(2025, 5, 12, 18, 0),
      ),
    ]);

    final notifier = container.read(
      habitHistoryProvider(testHabit.id).notifier,
    );
    await notifier.loadMonth(may2025);

    final state = container.read(habitHistoryProvider(testHabit.id));
    expect(state.selectedMonth.year, 2025);
    expect(state.selectedMonth.month, 5);
    expect(state.monthCompleted, 1);
    expect(state.monthMissed, 1);
    expect(state.monthSkipped, 1);
    expect(state.statusByDay[10], HabitLogStatus.completed);
    expect(state.statusByDay[11], HabitLogStatus.missed);
    expect(state.statusByDay[12], HabitLogStatus.skipped);
    expect(state.recentActivity.length, 3);
    // Recent activity is sorted descending by timestamp/date
    expect(state.recentActivity.first.id, 'log-3');
  });

  test(
    'navigates to previous month and blocks future months beyond current month',
    () async {
      final notifier = container.read(
        habitHistoryProvider(testHabit.id).notifier,
      );
      final initialMonth = container
          .read(habitHistoryProvider(testHabit.id))
          .selectedMonth;

      // previousMonth should navigate back 1 month
      notifier.previousMonth();
      await Future.delayed(const Duration(milliseconds: 10));
      final prevMonth = container
          .read(habitHistoryProvider(testHabit.id))
          .selectedMonth;
      final expectedPrevMonth = initialMonth.month == 1
          ? 12
          : initialMonth.month - 1;
      expect(prevMonth.month, expectedPrevMonth);

      // nextMonth should bring it back
      notifier.nextMonth();
      await Future.delayed(const Duration(milliseconds: 10));
      expect(
        container.read(habitHistoryProvider(testHabit.id)).selectedMonth.month,
        initialMonth.month,
      );

      // Attempting nextMonth past current month should be a no-op
      notifier.nextMonth();
      await Future.delayed(const Duration(milliseconds: 10));
      expect(
        container.read(habitHistoryProvider(testHabit.id)).selectedMonth.month,
        initialMonth.month,
      );
    },
  );
}
