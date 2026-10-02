import '../entities/zikr_entity.dart';
import '../entities/zikr_history_entity.dart';
import '../entities/zikr_reminder_entity.dart';

abstract class ZikrRepository {
  Future<List<ZikrEntity>> getAllZikrs();
  Future<List<ZikrEntity>> getCustomZikrs();
  Future<List<ZikrEntity>> getDefaultZikrs();
  Future<ZikrEntity?> getZikrById(String id);

  Future<void> addCustomZikr(ZikrEntity zikr);
  Future<void> updateZikrCount(String id, int newCount);
  Future<void> deleteCustomZikr(String id);

  Future<void> incrementCount(String zikrId);
  Future<void> undoLastIncrement(String zikrId);
  Future<void> resetCount(String zikrId);
  Future<void> setCount(String zikrId, int count);
  Future<void> updateTarget(String zikrId, int newTarget);

  Future<int> getTodayTotalDhikr();
  Future<double> getDailyGoalPercentage();
  Future<int> getStreakDays();
  Future<int> getAllTimeTotalDhikr();
  Future<int> getDailyGoal();

  Future<List<ZikrHistoryEntity>> getAllHistory();
  Future<List<ZikrHistoryEntity>> getHistoryForDate(DateTime date);
  Future<List<ZikrHistoryEntity>> getHistoryForZikr(String zikrId);

  Future<List<ZikrReminderEntity>> getReminders();
  Future<void> addReminder(ZikrReminderEntity reminder);
  Future<void> updateReminder(ZikrReminderEntity reminder);
  Future<void> deleteReminder(String id);
  Future<void> toggleReminder(String id, bool enabled);
}
