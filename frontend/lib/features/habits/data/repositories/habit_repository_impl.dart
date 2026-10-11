import '../../domain/entities/habit_entity.dart';
import '../../domain/entities/habit_log_entity.dart';
import '../../domain/repositories/habit_repository.dart';
import '../datasources/habit_local_datasource.dart';
import '../models/habit_log_model.dart';
import '../models/habit_model.dart';

class HabitRepositoryImpl implements HabitRepository {
  final HabitLocalDatasource _datasource;

  HabitRepositoryImpl({required HabitLocalDatasource datasource})
    : _datasource = datasource;

  @override
  Future<List<HabitEntity>> getAllHabits() async {
    final models = await _datasource.getAllHabits();
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<List<HabitEntity>> getActiveHabits() async {
    final models = await _datasource.getActiveHabits();
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<HabitEntity?> getHabitById(String id) async {
    final model = await _datasource.getHabitById(id);
    return model?.toEntity();
  }

  @override
  Future<void> createHabit(HabitEntity habit) async {
    await _datasource.saveHabit(HabitModel.fromEntity(habit));
  }

  @override
  Future<void> updateHabit(HabitEntity habit) async {
    final updated = habit.copyWith(updatedAt: DateTime.now());
    await _datasource.saveHabit(HabitModel.fromEntity(updated));
  }

  @override
  Future<void> archiveHabit(String id) async {
    final model = await _datasource.getHabitById(id);
    if (model != null) {
      final updated = model.toEntity().copyWith(
        isArchived: true,
        updatedAt: DateTime.now(),
      );
      await _datasource.saveHabit(HabitModel.fromEntity(updated));
    }
  }

  @override
  Future<void> unarchiveHabit(String id) async {
    final model = await _datasource.getHabitById(id);
    if (model != null) {
      final updated = model.toEntity().copyWith(
        isArchived: false,
        updatedAt: DateTime.now(),
      );
      await _datasource.saveHabit(HabitModel.fromEntity(updated));
    }
  }

  @override
  Future<void> deleteHabit(String id) async {
    await _datasource.deleteHabit(id);
  }

  @override
  Future<void> logHabit(HabitLogEntity log) async {
    await _datasource.saveLog(HabitLogModel.fromEntity(log));
  }

  @override
  Future<void> unlogHabit(String habitId, DateTime date) async {
    final existing = await _datasource.getLogForHabitAndDate(habitId, date);
    if (existing != null) {
      await _datasource.deleteLog(existing.id);
    }
  }

  @override
  Future<List<HabitLogEntity>> getLogsForHabit(String habitId) async {
    final models = await _datasource.getLogsForHabit(habitId);
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<List<HabitLogEntity>> getLogsForDateRange(
    DateTime start,
    DateTime end,
  ) async {
    final models = await _datasource.getLogsForDateRange(start, end);
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<HabitLogEntity?> getLogForHabitAndDate(
    String habitId,
    DateTime date,
  ) async {
    final model = await _datasource.getLogForHabitAndDate(habitId, date);
    return model?.toEntity();
  }
}
