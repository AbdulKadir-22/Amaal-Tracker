import 'package:amaal_tracker/features/habits/domain/entities/habit_entity.dart';
import 'package:amaal_tracker/features/habits/domain/entities/habit_log_entity.dart';
import 'package:amaal_tracker/features/habits/domain/enums/habit_frequency.dart';
import 'package:amaal_tracker/features/habits/domain/enums/habit_log_status.dart';
import 'package:amaal_tracker/features/habits/domain/repositories/habit_repository.dart';
import 'package:amaal_tracker/features/habits/presentation/providers/habit_provider.dart';
import 'package:amaal_tracker/features/habits/presentation/providers/habit_streak_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class MockStreakRepo implements HabitRepository {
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
    logs.add(log);
  }

  @override
  Future<void> unlogHabit(String habitId, DateTime date) async {
    logs.removeWhere((l) => l.habitId == habitId);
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
  ) async {
    final s = DateTime(start.year, start.month, start.day);
    final e = DateTime(end.year, end.month, end.day);
    return logs.where((l) {
      final d = DateTime(l.date.year, l.date.month, l.date.day);
      return (d.isAfter(s) || d.isAtSameMomentAs(s)) &&
          (d.isBefore(e) || d.isAtSameMomentAs(e));
    }).toList();
  }

  @override
  Future<List<HabitLogEntity>> getLogsForHabit(String habitId) async =>
      logs.where((l) => l.habitId == habitId).toList();
}

void main() {
  late MockStreakRepo mockRepo;
  late ProviderContainer container;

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

  setUp(() {
    mockRepo = MockStreakRepo();
    mockRepo.habits[habit1.id] = habit1;

    container = ProviderContainer(
      overrides: [habitRepositoryProvider.overrideWithValue(mockRepo)],
    );
  });

  tearDown(() {
    container.dispose();
  });

  test('loads global streak stats and heatmap data', () async {
    final now = DateTime.now();
    mockRepo.logs.add(
      HabitLogEntity(
        id: 'log-1',
        habitId: habit1.id,
        date: now,
        status: HabitLogStatus.completed,
        timestamp: now,
      ),
    );

    final notifier = container.read(habitStreakProvider(null).notifier);
    await notifier.load();

    final state = container.read(habitStreakProvider(null));
    expect(state.stats.totalDaysCompleted, greaterThanOrEqualTo(1));
    expect(state.heatmapData, isNotEmpty);
  });

  test(
    'month navigation selects previous month and blocks future months',
    () async {
      final notifier = container.read(habitStreakProvider(null).notifier);
      await notifier.load();

      final currentMonth = container
          .read(habitStreakProvider(null))
          .selectedMonth;

      notifier.previousMonth();
      final prevMonth = container.read(habitStreakProvider(null)).selectedMonth;
      final expectedPrevMonth = currentMonth.month == 1
          ? 12
          : currentMonth.month - 1;
      expect(prevMonth.month, expectedPrevMonth);

      // Navigating forward brings back to current
      notifier.nextMonth();
      expect(
        container.read(habitStreakProvider(null)).selectedMonth.month,
        currentMonth.month,
      );

      // Navigating past current month is blocked
      notifier.nextMonth();
      expect(
        container.read(habitStreakProvider(null)).selectedMonth.month,
        currentMonth.month,
      );
    },
  );
}
