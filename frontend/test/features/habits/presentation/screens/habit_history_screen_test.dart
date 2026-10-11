import 'package:amaal_tracker/features/habits/domain/entities/habit_entity.dart';
import 'package:amaal_tracker/features/habits/domain/entities/habit_log_entity.dart';
import 'package:amaal_tracker/features/habits/domain/enums/habit_frequency.dart';
import 'package:amaal_tracker/features/habits/domain/enums/habit_log_status.dart';
import 'package:amaal_tracker/features/habits/domain/repositories/habit_repository.dart';
import 'package:amaal_tracker/features/habits/presentation/providers/habit_provider.dart';
import 'package:amaal_tracker/features/habits/presentation/screens/habit_history_screen.dart';
import 'package:amaal_tracker/features/home/presentation/providers/home_state_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

class MockHabitHistoryRepo implements HabitRepository {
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

class FakeHomeStateNotifier extends StateNotifier<HomeState>
    implements HomeNotifier {
  FakeHomeStateNotifier()
    : super(const HomeState(hijriDate: '', gregorianDate: ''));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late MockHabitHistoryRepo mockRepo;

  final habit = HabitEntity(
    id: 'habit-hist-ui-1',
    name: 'Evening Dhikr',
    iconCodePoint: Icons.favorite.codePoint,
    colorValue: 0xFF2A9D8F,
    category: 'Zikr',
    frequency: HabitFrequency.daily,
    createdAt: DateTime(2025, 1, 1),
    updatedAt: DateTime(2025, 1, 1),
  );

  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  setUp(() {
    mockRepo = MockHabitHistoryRepo();
    mockRepo.habits[habit.id] = habit;
  });

  Widget createWidgetUnderTest() {
    return ProviderScope(
      overrides: [
        habitRepositoryProvider.overrideWithValue(mockRepo),
        homeStateProvider.overrideWith((ref) => FakeHomeStateNotifier()),
      ],
      child: MaterialApp(home: HabitHistoryScreen(habitId: habit.id)),
    );
  }

  testWidgets(
    'renders HabitHistoryScreen with month selector, calendar, and summary',
    (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final now = DateTime.now();
      mockRepo.logs.add(
        HabitLogEntity(
          id: 'hist-log-1',
          habitId: habit.id,
          date: DateTime(now.year, now.month, 1),
          status: HabitLogStatus.completed,
          timestamp: DateTime(now.year, now.month, 1, 12, 0),
        ),
      );

      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      // Verify AppBar title
      expect(find.text('Habit History'), findsOneWidget);
      // Verify Calendar day labels Mon - Sun
      expect(find.text('Mon'), findsOneWidget);
      expect(find.text('Sun'), findsOneWidget);
      // Verify Monthly summary metrics
      expect(find.text('Completed'), findsWidgets);
      expect(find.text('Missed'), findsWidgets);
      expect(find.text('Skipped'), findsWidgets);
      // Verify Recent Activity header
      expect(find.text('Recent Activity'), findsOneWidget);
      // Verify Recent Activity item date
      expect(find.textContaining('1 '), findsWidgets);
    },
  );
}
