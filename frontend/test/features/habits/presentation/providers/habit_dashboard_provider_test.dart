import 'package:amaal_tracker/features/habits/domain/entities/habit_entity.dart';
import 'package:amaal_tracker/features/habits/domain/entities/habit_log_entity.dart';
import 'package:amaal_tracker/features/habits/domain/enums/habit_frequency.dart';
import 'package:amaal_tracker/features/habits/domain/enums/habit_log_status.dart';
import 'package:amaal_tracker/features/habits/domain/repositories/habit_repository.dart';
import 'package:amaal_tracker/features/habits/presentation/providers/habit_dashboard_provider.dart';
import 'package:amaal_tracker/features/habits/presentation/providers/habit_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class MockDashboardHabitRepository implements HabitRepository {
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
  Future<List<HabitLogEntity>> getLogsForHabit(String habitId) async =>
      logs.where((l) => l.habitId == habitId).toList();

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
  Future<HabitLogEntity?> getLogForHabitAndDate(
    String habitId,
    DateTime date,
  ) async {
    final target = DateTime(date.year, date.month, date.day);
    try {
      return logs.firstWhere(
        (l) =>
            l.habitId == habitId &&
            DateTime(l.date.year, l.date.month, l.date.day) == target,
      );
    } catch (_) {
      return null;
    }
  }
}

void main() {
  late MockDashboardHabitRepository repo;
  late ProviderContainer container;

  final testHabitDaily = HabitEntity(
    id: 'h-daily',
    name: 'Morning Quran',
    iconCodePoint: 123,
    colorValue: 0xFF185538,
    category: 'Spiritual',
    frequency: HabitFrequency.daily,
    createdAt: DateTime.now().subtract(const Duration(days: 5)),
    updatedAt: DateTime.now().subtract(const Duration(days: 5)),
  );

  final testHabitWeekly = HabitEntity(
    id: 'h-weekly',
    name: 'Friday Surah Kahf',
    iconCodePoint: 456,
    colorValue: 0xFF2E9B45,
    category: 'Spiritual',
    frequency: HabitFrequency.weekly,
    createdAt: DateTime.now().subtract(const Duration(days: 5)),
    updatedAt: DateTime.now().subtract(const Duration(days: 5)),
  );

  final testHabitPersonal = HabitEntity(
    id: 'h-personal',
    name: 'Gym Workout',
    iconCodePoint: 789,
    colorValue: 0xFF0E6343,
    category: 'Personal',
    frequency: HabitFrequency.daily,
    createdAt: DateTime.now().subtract(const Duration(days: 5)),
    updatedAt: DateTime.now().subtract(const Duration(days: 5)),
  );

  setUp(() {
    repo = MockDashboardHabitRepository();
    repo.habits['h-daily'] = testHabitDaily;
    repo.habits['h-weekly'] = testHabitWeekly;
    repo.habits['h-personal'] = testHabitPersonal;

    container = ProviderContainer(
      overrides: [habitRepositoryProvider.overrideWithValue(repo)],
    );
  });

  tearDown(() {
    container.dispose();
  });

  test('loadDashboard populates habits and computes percent', () async {
    final notifier = container.read(habitDashboardProvider.notifier);
    await notifier.loadDashboard();

    final state = container.read(habitDashboardProvider);
    expect(state.allHabits.length, 3);
    expect(state.totalToday, 3);
    expect(state.completedToday, 0);
    expect(state.completionPercent, 0);
    expect(state.activeFilter, HabitFilter.all);
    expect(state.filteredHabits.length, 3);
  });

  test('filter switching correctly filters habits', () async {
    final notifier = container.read(habitDashboardProvider.notifier);
    await notifier.loadDashboard();

    notifier.setFilter(HabitFilter.daily);
    var state = container.read(habitDashboardProvider);
    expect(state.filteredHabits.length, 2); // h-daily and h-personal
    expect(
      state.filteredHabits.map((h) => h.id),
      containsAll(['h-daily', 'h-personal']),
    );

    notifier.setFilter(HabitFilter.weekly);
    state = container.read(habitDashboardProvider);
    expect(state.filteredHabits.length, 1);
    expect(state.filteredHabits.first.id, 'h-weekly');

    notifier.setFilter(HabitFilter.personal);
    state = container.read(habitDashboardProvider);
    expect(state.filteredHabits.length, 1);
    expect(state.filteredHabits.first.id, 'h-personal');

    notifier.setFilter(HabitFilter.all);
    state = container.read(habitDashboardProvider);
    expect(state.filteredHabits.length, 3);
  });

  test(
    'toggleHabitCompletion marks habit completed and then unlogs on second tap',
    () async {
      final notifier = container.read(habitDashboardProvider.notifier);
      await notifier.loadDashboard();

      // Toggle h-daily -> completed
      await notifier.toggleHabitCompletion('h-daily');

      var state = container.read(habitDashboardProvider);
      expect(state.todayStatusByHabitId['h-daily'], HabitLogStatus.completed);
      expect(state.completedToday, 1);
      expect(state.completionPercent, 33); // 1 / 3 = 33%

      // Toggle h-daily again -> unlog
      await notifier.toggleHabitCompletion('h-daily');

      state = container.read(habitDashboardProvider);
      expect(state.todayStatusByHabitId.containsKey('h-daily'), isFalse);
      expect(state.completedToday, 0);
      expect(state.completionPercent, 0);
    },
  );

  test('handles empty habit list gracefully without divide-by-zero', () async {
    repo.habits.clear();
    final notifier = container.read(habitDashboardProvider.notifier);
    await notifier.loadDashboard();

    final state = container.read(habitDashboardProvider);
    expect(state.allHabits, isEmpty);
    expect(state.filteredHabits, isEmpty);
    expect(state.totalToday, 0);
    expect(state.completedToday, 0);
    expect(state.completionPercent, 0);
    expect(state.currentStreak, 0);
  });
}
