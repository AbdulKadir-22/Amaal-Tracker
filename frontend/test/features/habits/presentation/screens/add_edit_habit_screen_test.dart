import 'package:amaal_tracker/features/habits/domain/entities/habit_entity.dart';
import 'package:amaal_tracker/features/habits/domain/entities/habit_log_entity.dart';
import 'package:amaal_tracker/features/habits/domain/enums/habit_frequency.dart';
import 'package:amaal_tracker/features/habits/domain/repositories/habit_repository.dart';
import 'package:amaal_tracker/features/habits/presentation/providers/habit_provider.dart';
import 'package:amaal_tracker/features/habits/presentation/screens/add_edit_habit_screen.dart';
import 'package:amaal_tracker/features/home/presentation/providers/home_state_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

class MockHabitRepository implements HabitRepository {
  final Map<String, HabitEntity> habits = {};

  @override
  Future<void> createHabit(HabitEntity habit) async {
    habits[habit.id] = habit;
  }

  @override
  Future<void> updateHabit(HabitEntity habit) async {
    habits[habit.id] = habit;
  }

  @override
  Future<HabitEntity?> getHabitById(String id) async {
    return habits[id];
  }

  @override
  Future<List<HabitEntity>> getActiveHabits() async {
    return habits.values.where((h) => !h.isArchived).toList();
  }

  @override
  Future<List<HabitEntity>> getAllHabits() async {
    return habits.values.toList();
  }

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
  Future<void> logHabit(HabitLogEntity log) async {}

  @override
  Future<void> unlogHabit(String habitId, DateTime date) async {}

  @override
  Future<HabitLogEntity?> getLogForHabitAndDate(
    String habitId,
    DateTime date,
  ) async => null;

  @override
  Future<List<HabitLogEntity>> getLogsForDateRange(
    DateTime start,
    DateTime end,
  ) async => [];

  @override
  Future<List<HabitLogEntity>> getLogsForHabit(String habitId) async => [];
}

class FakeHomeNotifier extends StateNotifier<HomeState>
    implements HomeNotifier {
  FakeHomeNotifier() : super(const HomeState(hijriDate: '', gregorianDate: ''));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late MockHabitRepository mockRepo;

  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  setUp(() {
    mockRepo = MockHabitRepository();
  });

  Widget createWidgetUnderTest({String? habitId}) {
    return ProviderScope(
      overrides: [
        habitRepositoryProvider.overrideWithValue(mockRepo),
        homeStateProvider.overrideWith((ref) => FakeHomeNotifier()),
      ],
      child: MaterialApp(home: AddEditHabitScreen(habitId: habitId)),
    );
  }

  group('AddEditHabitScreen Widget Tests', () {
    testWidgets('renders create mode with all key form components', (
      tester,
    ) async {
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      expect(find.text('Add New Habit'), findsOneWidget);
      expect(find.text('Build a better you'), findsOneWidget);
      expect(find.text('Habit Name'), findsOneWidget);
      expect(find.text('Description (Optional)'), findsOneWidget);
      expect(find.text('Icon & Color'), findsOneWidget);
      expect(find.text('Category'), findsOneWidget);
      expect(find.text('Frequency'), findsOneWidget);
      expect(find.text('Save Habit'), findsOneWidget);
      expect(find.text('Target (Optional)'), findsNothing);
      expect(find.text('Preferred Time (Optional)'), findsNothing);
      expect(find.text('Reminder'), findsNothing);
      expect(find.text('Link to Goal (Optional)'), findsNothing);
    });

    testWidgets('shows validation error when saving with empty name', (
      tester,
    ) async {
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      final saveButton = find.byKey(const Key('save_habit_button'));
      expect(saveButton, findsOneWidget);

      await tester.tap(saveButton);
      await tester.pumpAndSettle();

      expect(find.text('Habit name is required'), findsOneWidget);
    });

    testWidgets('saves new habit and creates record in repository', (
      tester,
    ) async {
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      final nameField = find.byKey(const Key('habit_name_field'));
      expect(nameField, findsOneWidget);

      await tester.enterText(nameField, 'Night Dhikr');
      await tester.pumpAndSettle();

      final saveButton = find.byKey(const Key('save_habit_button'));
      await tester.tap(saveButton);
      await tester.pumpAndSettle();

      expect(
        mockRepo.habits.values.any((h) => h.name == 'Night Dhikr'),
        isTrue,
      );
    });

    testWidgets('renders edit mode with prefilled habit data', (tester) async {
      final habit = HabitEntity(
        id: 'h-edit-1',
        name: 'Existing Habit',
        description: 'Existing Description',
        iconCodePoint: 12345,
        colorValue: 0xFF0E6343,
        category: 'Spiritual',
        frequency: HabitFrequency.daily,
        target: 3,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      await mockRepo.createHabit(habit);

      await tester.pumpWidget(createWidgetUnderTest(habitId: 'h-edit-1'));
      await tester.pumpAndSettle();

      expect(find.text('Edit Habit'), findsOneWidget);
      expect(find.text('Existing Habit'), findsOneWidget);
      expect(find.text('Existing Description'), findsOneWidget);
      expect(find.byIcon(Icons.more_horiz_rounded), findsOneWidget);
    });
  });
}
