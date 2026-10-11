import 'package:amaal_tracker/features/habits/domain/entities/habit_entity.dart';
import 'package:amaal_tracker/features/habits/domain/entities/habit_log_entity.dart';
import 'package:amaal_tracker/features/habits/domain/enums/habit_frequency.dart';
import 'package:amaal_tracker/features/habits/domain/repositories/habit_repository.dart';
import 'package:amaal_tracker/features/habits/presentation/providers/habit_provider.dart';
import 'package:amaal_tracker/features/habits/presentation/screens/habit_dashboard_screen.dart';
import 'package:amaal_tracker/features/home/presentation/providers/home_state_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

class MockDashboardWidgetRepo implements HabitRepository {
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

class FakeHomeStateNotifier extends StateNotifier<HomeState>
    implements HomeNotifier {
  FakeHomeStateNotifier()
    : super(const HomeState(hijriDate: '', gregorianDate: ''));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late MockDashboardWidgetRepo mockRepo;

  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  setUp(() {
    mockRepo = MockDashboardWidgetRepo();
  });

  Widget createWidgetUnderTest() {
    return ProviderScope(
      overrides: [
        habitRepositoryProvider.overrideWithValue(mockRepo),
        homeStateProvider.overrideWith((ref) => FakeHomeStateNotifier()),
      ],
      child: const MaterialApp(home: HabitDashboardScreen()),
    );
  }

  testWidgets('renders empty state when no habits exist', (tester) async {
    await tester.pumpWidget(createWidgetUnderTest());
    await tester.pumpAndSettle();

    expect(find.text('My Habits'), findsOneWidget);
    expect(find.text("Today's Progress"), findsOneWidget);
    expect(find.text('No habits yet'), findsOneWidget);
    expect(find.byKey(const Key('add_habit_button')), findsOneWidget);
  });

  testWidgets(
    'renders habit list, filter tabs switch list, and circle toggles completion',
    (tester) async {
      final habit1 = HabitEntity(
        id: 'h-1',
        name: 'Read Quran',
        iconCodePoint: Icons.menu_book_rounded.codePoint,
        colorValue: 0xFF185538,
        category: 'Spiritual',
        frequency: HabitFrequency.daily,
        createdAt: DateTime.now().subtract(const Duration(days: 3)),
        updatedAt: DateTime.now().subtract(const Duration(days: 3)),
      );

      final habit2 = HabitEntity(
        id: 'h-2',
        name: 'Weekly Fasting',
        iconCodePoint: Icons.nightlight_round.codePoint,
        colorValue: 0xFF0E6343,
        category: 'Spiritual',
        frequency: HabitFrequency.weekly,
        createdAt: DateTime.now().subtract(const Duration(days: 3)),
        updatedAt: DateTime.now().subtract(const Duration(days: 3)),
      );

      await mockRepo.createHabit(habit1);
      await mockRepo.createHabit(habit2);

      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      // Check header and cards
      expect(find.text('My Habits'), findsOneWidget);
      expect(find.text("Today's Progress"), findsOneWidget);
      expect(find.text('Read Quran'), findsOneWidget);
      expect(find.text('Weekly Fasting'), findsOneWidget);

      // Switch to Weekly tab
      await tester.tap(find.text('Weekly'));
      await tester.pumpAndSettle();

      expect(find.text('Read Quran'), findsNothing);
      expect(find.text('Weekly Fasting'), findsOneWidget);

      // Switch back to All
      await tester.tap(find.text('All'));
      await tester.pumpAndSettle();

      expect(find.text('Read Quran'), findsOneWidget);
      expect(find.text('Weekly Fasting'), findsOneWidget);

      // Initial check state: 0 / 2 completed (0%)
      expect(find.text('0 / 2'), findsOneWidget);
      expect(find.text('0%'), findsOneWidget);

      // Tap circle of 'Read Quran'
      final checkIconsBefore = find.byIcon(Icons.check_rounded);
      expect(checkIconsBefore, findsNothing);

      // Tap completion circle of 'Read Quran'
      await tester.tap(find.byKey(const Key('habit_toggle_h-1')));
      await tester.pumpAndSettle();

      // Verify checked
      expect(find.byIcon(Icons.check_rounded), findsOneWidget);
      expect(find.text('1 / 2'), findsOneWidget);
      expect(find.text('50%'), findsOneWidget);
    },
  );
}
