import 'dart:io';
import 'package:amaal_tracker/features/habits/data/datasources/habit_local_datasource.dart';
import 'package:amaal_tracker/features/habits/data/habit_hive_registrar.dart';
import 'package:amaal_tracker/features/habits/data/models/habit_log_model.dart';
import 'package:amaal_tracker/features/habits/data/models/habit_model.dart';
import 'package:amaal_tracker/features/habits/data/repositories/habit_repository_impl.dart';
import 'package:amaal_tracker/features/habits/domain/entities/habit_entity.dart';
import 'package:amaal_tracker/features/habits/domain/entities/habit_log_entity.dart';
import 'package:amaal_tracker/features/habits/domain/enums/habit_frequency.dart';
import 'package:amaal_tracker/features/habits/domain/enums/habit_log_status.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

void main() {
  late Directory tempDir;
  late Box<HabitModel> habitsBox;
  late Box<HabitLogModel> habitLogsBox;
  late HabitLocalDatasourceImpl datasource;
  late HabitRepositoryImpl repository;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('habit_repo_test');
    Hive.init(tempDir.path);
    await HabitHiveRegistrar.registerAdaptersAndOpenBoxes();
  });

  tearDownAll(() async {
    await Hive.close();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  setUp(() async {
    final timestamp = DateTime.now().microsecondsSinceEpoch;
    habitsBox = await Hive.openBox<HabitModel>('habits_repo_box_$timestamp');
    habitLogsBox = await Hive.openBox<HabitLogModel>(
      'habit_logs_repo_box_$timestamp',
    );
    datasource = HabitLocalDatasourceImpl(
      habitsBox: habitsBox,
      habitLogsBox: habitLogsBox,
    );
    repository = HabitRepositoryImpl(datasource: datasource);
  });

  tearDown(() async {
    await habitsBox.deleteFromDisk();
    await habitLogsBox.deleteFromDisk();
  });

  HabitEntity createTestEntity({
    String id = 'entity-1',
    String name = 'Daily Exercise',
    bool isArchived = false,
  }) {
    final now = DateTime.now();
    return HabitEntity(
      id: id,
      name: name,
      iconCodePoint: 54321,
      colorValue: 0xFF654321,
      category: 'Health',
      frequency: HabitFrequency.daily,
      target: 1,
      isArchived: isArchived,
      createdAt: now,
      updatedAt: now,
    );
  }

  group('HabitRepositoryImpl - Habit operations', () {
    test('createHabit, getAllHabits, and getActiveHabits', () async {
      final habit1 = createTestEntity(id: 'h-1', name: 'Habit 1');
      final habit2 = createTestEntity(
        id: 'h-2',
        name: 'Habit 2',
        isArchived: true,
      );

      await repository.createHabit(habit1);
      await repository.createHabit(habit2);

      final all = await repository.getAllHabits();
      expect(all.length, 2);

      final active = await repository.getActiveHabits();
      expect(active.length, 1);
      expect(active.first.id, 'h-1');
    });

    test('getHabitById returns mapped entity', () async {
      final habit = createTestEntity(id: 'h-target', name: 'Target Habit');
      await repository.createHabit(habit);

      final result = await repository.getHabitById('h-target');
      expect(result, isNotNull);
      expect(result!.id, 'h-target');
      expect(result.name, 'Target Habit');
    });

    test('updateHabit persists changes', () async {
      final habit = createTestEntity(id: 'h-update', name: 'Initial Name');
      await repository.createHabit(habit);

      final updated = habit.copyWith(name: 'Updated Name', target: 2);
      await repository.updateHabit(updated);

      final fetched = await repository.getHabitById('h-update');
      expect(fetched, isNotNull);
      expect(fetched!.name, 'Updated Name');
      expect(fetched.target, 2);
    });

    test('archiveHabit and unarchiveHabit toggle isArchived', () async {
      final habit = createTestEntity(id: 'h-archive', isArchived: false);
      await repository.createHabit(habit);

      await repository.archiveHabit('h-archive');
      var fetched = await repository.getHabitById('h-archive');
      expect(fetched!.isArchived, isTrue);

      var active = await repository.getActiveHabits();
      expect(active.any((h) => h.id == 'h-archive'), isFalse);

      await repository.unarchiveHabit('h-archive');
      fetched = await repository.getHabitById('h-archive');
      expect(fetched!.isArchived, isFalse);

      active = await repository.getActiveHabits();
      expect(active.any((h) => h.id == 'h-archive'), isTrue);
    });

    test('deleteHabit removes habit from repository', () async {
      final habit = createTestEntity(id: 'h-del');
      await repository.createHabit(habit);

      await repository.deleteHabit('h-del');
      final fetched = await repository.getHabitById('h-del');
      expect(fetched, isNull);
    });
  });

  group('HabitRepositoryImpl - Habit Log operations', () {
    test('logHabit and getLogsForHabit', () async {
      final log = HabitLogEntity(
        id: 'log-1',
        habitId: 'h-1',
        date: DateTime(2026, 10, 11),
        status: HabitLogStatus.completed,
        timestamp: DateTime.now(),
      );

      await repository.logHabit(log);

      final logs = await repository.getLogsForHabit('h-1');
      expect(logs.length, 1);
      expect(logs.first.id, 'log-1');
      expect(logs.first.status, HabitLogStatus.completed);
    });

    test('getLogForHabitAndDate retrieves correct log ignoring time', () async {
      final log = HabitLogEntity(
        id: 'log-2',
        habitId: 'h-1',
        date: DateTime(2026, 10, 11, 8, 15),
        status: HabitLogStatus.skipped,
        timestamp: DateTime.now(),
      );

      await repository.logHabit(log);

      final found = await repository.getLogForHabitAndDate(
        'h-1',
        DateTime(2026, 10, 11, 22, 00),
      );
      expect(found, isNotNull);
      expect(found!.id, 'log-2');
      expect(found.status, HabitLogStatus.skipped);
    });

    test('getLogsForDateRange returns logs within bounds', () async {
      final log1 = HabitLogEntity(
        id: 'log-a',
        habitId: 'h-1',
        date: DateTime(2026, 10, 5),
        status: HabitLogStatus.completed,
        timestamp: DateTime.now(),
      );
      final log2 = HabitLogEntity(
        id: 'log-b',
        habitId: 'h-2',
        date: DateTime(2026, 10, 8),
        status: HabitLogStatus.missed,
        timestamp: DateTime.now(),
      );
      final log3 = HabitLogEntity(
        id: 'log-c',
        habitId: 'h-1',
        date: DateTime(2026, 10, 20),
        status: HabitLogStatus.completed,
        timestamp: DateTime.now(),
      );

      await repository.logHabit(log1);
      await repository.logHabit(log2);
      await repository.logHabit(log3);

      final range = await repository.getLogsForDateRange(
        DateTime(2026, 10, 1),
        DateTime(2026, 10, 10),
      );

      expect(range.length, 2);
      final ids = range.map((l) => l.id).toList();
      expect(ids, containsAll(['log-a', 'log-b']));
      expect(ids, isNot(contains('log-c')));
    });
  });
}
