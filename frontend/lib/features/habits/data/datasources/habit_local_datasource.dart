import 'package:hive/hive.dart';
import '../../../../constants/storage/storage_keys.dart';
import '../models/habit_log_model.dart';
import '../models/habit_model.dart';

abstract class HabitLocalDatasource {
  Future<List<HabitModel>> getAllHabits();
  Future<List<HabitModel>> getActiveHabits();
  Future<HabitModel?> getHabitById(String id);
  Future<void> saveHabit(HabitModel habit);
  Future<void> deleteHabit(String id);

  Future<void> saveLog(HabitLogModel log);
  Future<List<HabitLogModel>> getLogsForHabit(String habitId);
  Future<List<HabitLogModel>> getLogsForDateRange(DateTime start, DateTime end);
  Future<HabitLogModel?> getLogForHabitAndDate(String habitId, DateTime date);
  Future<void> deleteLog(String id);
}

class HabitLocalDatasourceImpl implements HabitLocalDatasource {
  Box<HabitModel>? _habitsBox;
  Box<HabitLogModel>? _habitLogsBox;

  HabitLocalDatasourceImpl({
    Box<HabitModel>? habitsBox,
    Box<HabitLogModel>? habitLogsBox,
  }) : _habitsBox = habitsBox,
       _habitLogsBox = habitLogsBox;

  Box<HabitModel> get habitsBox {
    _habitsBox ??= Hive.box<HabitModel>(StorageKeys.habitsBox);
    return _habitsBox!;
  }

  Box<HabitLogModel> get habitLogsBox {
    _habitLogsBox ??= Hive.box<HabitLogModel>(StorageKeys.habitLogsBox);
    return _habitLogsBox!;
  }

  DateTime _normaliseDate(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  Future<List<HabitModel>> getAllHabits() async {
    final box = habitsBox;
    final habits = box.values.toList();
    habits.sort((a, b) => b.createdAtIso.compareTo(a.createdAtIso));
    return habits;
  }

  @override
  Future<List<HabitModel>> getActiveHabits() async {
    final box = habitsBox;
    final habits = box.values.where((h) => !h.isArchived).toList();
    habits.sort((a, b) => b.createdAtIso.compareTo(a.createdAtIso));
    return habits;
  }

  @override
  Future<HabitModel?> getHabitById(String id) async {
    final box = habitsBox;
    return box.get(id);
  }

  @override
  Future<void> saveHabit(HabitModel habit) async {
    final box = habitsBox;
    await box.put(habit.id, habit);
  }

  @override
  Future<void> deleteHabit(String id) async {
    final box = habitsBox;
    await box.delete(id);

    // Also remove logs associated with this habit
    final lBox = habitLogsBox;
    final keysToDelete = <dynamic>[];
    for (final key in lBox.keys) {
      final log = lBox.get(key);
      if (log != null && log.habitId == id) {
        keysToDelete.add(key);
      }
    }
    for (final key in keysToDelete) {
      await lBox.delete(key);
    }
  }

  @override
  Future<void> saveLog(HabitLogModel log) async {
    final box = habitLogsBox;
    final normDate = _normaliseDate(
      DateTime.tryParse(log.dateIso) ?? DateTime.now(),
    );
    final normalisedLog = HabitLogModel(
      id: log.id,
      habitId: log.habitId,
      dateIso: normDate.toIso8601String(),
      statusName: log.statusName,
      timestampIso: log.timestampIso,
    );

    // Check if an existing log for the same habit & date exists
    for (final key in box.keys) {
      final existing = box.get(key);
      if (existing != null &&
          existing.habitId == normalisedLog.habitId &&
          _isSameDay(
            DateTime.tryParse(existing.dateIso) ?? DateTime(1970),
            normDate,
          )) {
        if (existing.id != normalisedLog.id) {
          await box.delete(key);
        }
      }
    }

    await box.put(normalisedLog.id, normalisedLog);
  }

  @override
  Future<List<HabitLogModel>> getLogsForHabit(String habitId) async {
    final box = habitLogsBox;
    final logs = box.values.where((l) => l.habitId == habitId).toList();
    logs.sort((a, b) => b.dateIso.compareTo(a.dateIso));
    return logs;
  }

  @override
  Future<List<HabitLogModel>> getLogsForDateRange(
    DateTime start,
    DateTime end,
  ) async {
    final box = habitLogsBox;
    final startDate = _normaliseDate(start);
    final endDate = _normaliseDate(end);

    final logs = box.values.where((l) {
      final parsed = DateTime.tryParse(l.dateIso);
      if (parsed == null) return false;
      final logDate = _normaliseDate(parsed);
      return (logDate.isAfter(startDate) ||
              logDate.isAtSameMomentAs(startDate)) &&
          (logDate.isBefore(endDate) || logDate.isAtSameMomentAs(endDate));
    }).toList();

    logs.sort((a, b) => b.dateIso.compareTo(a.dateIso));
    return logs;
  }

  @override
  Future<HabitLogModel?> getLogForHabitAndDate(
    String habitId,
    DateTime date,
  ) async {
    final box = habitLogsBox;
    final targetDate = _normaliseDate(date);

    for (final log in box.values) {
      if (log.habitId == habitId) {
        final parsed = DateTime.tryParse(log.dateIso);
        if (parsed != null && _isSameDay(parsed, targetDate)) {
          return log;
        }
      }
    }
    return null;
  }

  @override
  Future<void> deleteLog(String id) async {
    final box = habitLogsBox;
    await box.delete(id);
  }
}
