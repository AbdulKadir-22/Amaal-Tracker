import 'package:amaal_tracker/features/habits/domain/entities/habit_entity.dart';
import 'package:amaal_tracker/features/habits/domain/entities/habit_log_entity.dart';
import 'package:amaal_tracker/features/habits/domain/enums/habit_frequency.dart';
import 'package:amaal_tracker/features/habits/domain/repositories/habit_repository.dart';
import 'package:amaal_tracker/features/habits/presentation/providers/habit_form_provider.dart';
import 'package:amaal_tracker/features/habits/presentation/providers/habit_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeHabitRepository implements HabitRepository {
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

void main() {
  late FakeHabitRepository fakeRepo;
  late ProviderContainer container;

  setUp(() {
    fakeRepo = FakeHabitRepository();
    container = ProviderContainer(
      overrides: [habitRepositoryProvider.overrideWithValue(fakeRepo)],
    );
  });

  tearDown(() {
    container.dispose();
  });

  group('HabitFormNotifier Tests', () {
    test('initial state has valid defaults', () {
      final state = container.read(habitFormProvider);

      expect(state.name, isEmpty);
      expect(state.target, 1);
      expect(state.category, 'Personal');
      expect(state.frequency, HabitFrequency.daily);
      expect(state.reminderEnabled, isFalse);
      expect(state.isEditing, isFalse);
      expect(state.isDirty, isFalse);
    });

    test('field setters update state and mark dirty', () {
      final notifier = container.read(habitFormProvider.notifier);

      notifier.setName('Read Quran');
      notifier.setDescription('Daily 1 juz');
      notifier.setCategory('Spiritual');
      notifier.setFrequency(HabitFrequency.weekly);
      notifier.setTarget(3);
      notifier.setIcon(999);
      notifier.setColor(0xFF112233);

      final state = container.read(habitFormProvider);
      expect(state.name, 'Read Quran');
      expect(state.description, 'Daily 1 juz');
      expect(state.category, 'Spiritual');
      expect(state.frequency, HabitFrequency.weekly);
      expect(state.target, 3);
      expect(state.iconCodePoint, 999);
      expect(state.colorValue, 0xFF112233);
      expect(state.isDirty, isTrue);
    });

    test('validation fails when name is empty', () {
      final notifier = container.read(habitFormProvider.notifier);

      final isValid = notifier.validate();
      expect(isValid, isFalse);

      final state = container.read(habitFormProvider);
      expect(state.errors['name'], isNotNull);
    });

    test('validation fails when reminderEnabled but reminderTime is null', () {
      final notifier = container.read(habitFormProvider.notifier);
      notifier.setName('Morning Walk');
      notifier.setReminderEnabled(true);
      notifier.setReminderTime(null);

      final isValid = notifier.validate();
      expect(isValid, isFalse);

      final state = container.read(habitFormProvider);
      expect(state.errors['reminderTime'], isNotNull);
    });

    test('validation passes when name is filled and reminder is valid', () {
      final notifier = container.read(habitFormProvider.notifier);
      notifier.setName('Fajr Prayer');
      notifier.setReminderEnabled(true);
      notifier.setReminderTime(DateTime(2026, 1, 1, 5, 0));

      final isValid = notifier.validate();
      expect(isValid, isTrue);

      final state = container.read(habitFormProvider);
      expect(state.errors, isEmpty);
    });

    test('save in create mode creates habit and returns id', () async {
      final notifier = container.read(habitFormProvider.notifier);
      notifier.setName('Duha Prayer');
      notifier.setCategory('Spiritual');

      final id = await notifier.save();

      expect(id, isNotNull);
      expect(fakeRepo.habits.containsKey(id), isTrue);
      expect(fakeRepo.habits[id]!.name, 'Duha Prayer');
      expect(fakeRepo.habits[id]!.target, 1);
    });

    test(
      'loadHabit loads existing habit into edit mode and saves updates',
      () async {
        final existing = HabitEntity(
          id: 'h-100',
          name: 'Original Habit',
          iconCodePoint: 123,
          colorValue: 0xFF111111,
          category: 'Health',
          frequency: HabitFrequency.daily,
          target: 2,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        await fakeRepo.createHabit(existing);

        final notifier = container.read(habitFormProvider.notifier);
        await notifier.loadHabit('h-100');

        var state = container.read(habitFormProvider);
        expect(state.isEditing, isTrue);
        expect(state.id, 'h-100');
        expect(state.name, 'Original Habit');
        expect(state.target, 2);

        notifier.setName('Edited Habit');
        notifier.setTarget(5);

        final savedId = await notifier.save();
        expect(savedId, 'h-100');

        final updated = fakeRepo.habits['h-100'];
        expect(updated!.name, 'Edited Habit');
        expect(updated.target, 5);
      },
    );

    test('reset clears form state', () {
      final notifier = container.read(habitFormProvider.notifier);
      notifier.setName('Test');
      notifier.setTarget(10);

      notifier.reset();

      final state = container.read(habitFormProvider);
      expect(state.name, isEmpty);
      expect(state.target, 1);
      expect(state.isEditing, isFalse);
    });
  });
}
