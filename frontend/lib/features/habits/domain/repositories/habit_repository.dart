import '../entities/habit_entity.dart';
import '../entities/habit_log_entity.dart';

abstract class HabitRepository {
  Future<List<HabitEntity>> getAllHabits();
  Future<List<HabitEntity>> getActiveHabits();
  Future<HabitEntity?> getHabitById(String id);
  Future<void> createHabit(HabitEntity habit);
  Future<void> updateHabit(HabitEntity habit);
  Future<void> archiveHabit(String id);
  Future<void> unarchiveHabit(String id);
  Future<void> deleteHabit(String id);
  Future<void> logHabit(HabitLogEntity log);
  Future<void> unlogHabit(String habitId, DateTime date);
  Future<List<HabitLogEntity>> getLogsForHabit(String habitId);
  Future<List<HabitLogEntity>> getLogsForDateRange(
    DateTime start,
    DateTime end,
  );
  Future<HabitLogEntity?> getLogForHabitAndDate(String habitId, DateTime date);
}
