import 'dart:io';
import 'package:amaal_tracker/features/habits/data/datasources/habit_local_datasource.dart';
import 'package:amaal_tracker/features/habits/data/habit_hive_registrar.dart';
import 'package:amaal_tracker/features/habits/data/models/habit_log_model.dart';
import 'package:amaal_tracker/features/habits/data/models/habit_model.dart';
import 'package:amaal_tracker/features/habits/domain/enums/habit_frequency.dart';
import 'package:amaal_tracker/features/habits/domain/enums/habit_log_status.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

void main() {
  late Directory tempDir;
  late Box<HabitModel> habitsBox;
  late Box<HabitLogModel> habitLogsBox;
  late HabitLocalDatasourceImpl datasource;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('habit_datasource_test');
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
    habitsBox = await Hive.openBox<HabitModel>('habits_test_$timestamp');
    habitLogsBox = await Hive.openBox<HabitLogModel>(
      'habit_logs_test_$timestamp',
    );
    datasource = HabitLocalDatasourceImpl(
      habitsBox: habitsBox,
      habitLogsBox: habitLogsBox,
    );
  });

  tearDown(() async {
    await habitsBox.deleteFromDisk();
    await habitLogsBox.deleteFromDisk();
  });

  HabitModel createTestHabitModel({
    String id = 'habit-1',
    String name = 'Morning Quran',
    bool isArchived = false,
  }) {
    final now = DateTime.now().toIso8601String();
    return HabitModel(
      id: id,
      name: name,
      iconCodePoint: 123,
      colorValue: 0xFF123456,
      category: 'Spiritual',
      frequencyName: HabitFrequency.daily.name,
      target: 1,
      isArchived: isArchived,
      createdAtIso: now,
      updatedAtIso: now,
    );
  }

  group('HabitLocalDatasource - Habits CRUD', () {
    test('saveHabit and getAllHabits returns saved habit', () async {
      final habit = createTestHabitModel();
      await datasource.saveHabit(habit);

      final habits = await datasource.getAllHabits();
      expect(habits.length, 1);
      expect(habits.first.id, habit.id);
      expect(habits.first.name, 'Morning Quran');
    });

    test('getActiveHabits filters out archived habits', () async {
      final active = createTestHabitModel(id: 'h-active', isArchived: false);
      final archived = createTestHabitModel(id: 'h-archived', isArchived: true);

      await datasource.saveHabit(active);
      await datasource.saveHabit(archived);

      final all = await datasource.getAllHabits();
      expect(all.length, 2);

      final activeList = await datasource.getActiveHabits();
      expect(activeList.length, 1);
      expect(activeList.first.id, 'h-active');
    });

    test('getHabitById returns correct habit or null', () async {
      final habit = createTestHabitModel(id: 'h-100');
      await datasource.saveHabit(habit);

      final found = await datasource.getHabitById('h-100');
      expect(found, isNotNull);
      expect(found!.id, 'h-100');

      final notFound = await datasource.getHabitById('non-existent');
      expect(notFound, isNull);
    });

    test('deleteHabit removes habit and associated logs', () async {
      final habit = createTestHabitModel(id: 'h-del');
      await datasource.saveHabit(habit);

      final log = HabitLogModel(
        id: 'log-1',
        habitId: 'h-del',
        dateIso: DateTime(2026, 10, 11).toIso8601String(),
        statusName: HabitLogStatus.completed.name,
        timestampIso: DateTime.now().toIso8601String(),
      );
      await datasource.saveLog(log);

      await datasource.deleteHabit('h-del');

      final habitFound = await datasource.getHabitById('h-del');
      expect(habitFound, isNull);

      final logs = await datasource.getLogsForHabit('h-del');
      expect(logs, isEmpty);
    });
  });

  group('HabitLocalDatasource - Habit Logs', () {
    test('saveLog normalises date and retrieves by habit and date', () async {
      final nowWithTime = DateTime(2026, 10, 11, 14, 30, 45);
      final log = HabitLogModel(
        id: 'log-10',
        habitId: 'h-1',
        dateIso: nowWithTime.toIso8601String(),
        statusName: HabitLogStatus.completed.name,
        timestampIso: nowWithTime.toIso8601String(),
      );

      await datasource.saveLog(log);

      // Query with different time on the same date
      final queryDate = DateTime(2026, 10, 11, 23, 59, 59);
      final fetched = await datasource.getLogForHabitAndDate('h-1', queryDate);

      expect(fetched, isNotNull);
      expect(fetched!.id, 'log-10');
      expect(fetched.toEntity().date, DateTime(2026, 10, 11));
    });

    test('logging same habit on same date replaces earlier log', () async {
      final date = DateTime(2026, 10, 11);
      final log1 = HabitLogModel(
        id: 'log-initial',
        habitId: 'h-1',
        dateIso: date.toIso8601String(),
        statusName: HabitLogStatus.missed.name,
        timestampIso: DateTime.now().toIso8601String(),
      );
      await datasource.saveLog(log1);

      final log2 = HabitLogModel(
        id: 'log-updated',
        habitId: 'h-1',
        dateIso: date.toIso8601String(),
        statusName: HabitLogStatus.completed.name,
        timestampIso: DateTime.now().toIso8601String(),
      );
      await datasource.saveLog(log2);

      final logs = await datasource.getLogsForHabit('h-1');
      expect(logs.length, 1);
      expect(logs.first.statusName, HabitLogStatus.completed.name);
    });

    test('getLogsForDateRange filters correctly within date range', () async {
      final log1 = HabitLogModel(
        id: 'log-oct-1',
        habitId: 'h-1',
        dateIso: DateTime(2026, 10, 1).toIso8601String(),
        statusName: HabitLogStatus.completed.name,
        timestampIso: DateTime.now().toIso8601String(),
      );
      final log2 = HabitLogModel(
        id: 'log-oct-5',
        habitId: 'h-1',
        dateIso: DateTime(2026, 10, 5).toIso8601String(),
        statusName: HabitLogStatus.completed.name,
        timestampIso: DateTime.now().toIso8601String(),
      );
      final log3 = HabitLogModel(
        id: 'log-oct-10',
        habitId: 'h-1',
        dateIso: DateTime(2026, 10, 10).toIso8601String(),
        statusName: HabitLogStatus.skipped.name,
        timestampIso: DateTime.now().toIso8601String(),
      );
      final log4 = HabitLogModel(
        id: 'log-oct-15',
        habitId: 'h-1',
        dateIso: DateTime(2026, 10, 15).toIso8601String(),
        statusName: HabitLogStatus.completed.name,
        timestampIso: DateTime.now().toIso8601String(),
      );

      await datasource.saveLog(log1);
      await datasource.saveLog(log2);
      await datasource.saveLog(log3);
      await datasource.saveLog(log4);

      // Query range from Oct 4 to Oct 11
      final rangeLogs = await datasource.getLogsForDateRange(
        DateTime(2026, 10, 4),
        DateTime(2026, 10, 11),
      );

      expect(rangeLogs.length, 2);
      final ids = rangeLogs.map((l) => l.id).toList();
      expect(ids, containsAll(['log-oct-5', 'log-oct-10']));
      expect(ids, isNot(contains('log-oct-1')));
      expect(ids, isNot(contains('log-oct-15')));
    });
  });
}
