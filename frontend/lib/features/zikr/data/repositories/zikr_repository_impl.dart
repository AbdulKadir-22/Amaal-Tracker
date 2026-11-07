import '../../domain/entities/zikr_entity.dart';
import '../../domain/entities/zikr_history_entity.dart';
import '../../domain/entities/zikr_reminder_entity.dart';
import '../../domain/repositories/zikr_repository.dart';
import '../datasources/zikr_local_datasource.dart';
import '../models/zikr_model.dart';
import '../models/zikr_reminder_model.dart';

class ZikrRepositoryImpl implements ZikrRepository {
  final ZikrLocalDatasource localDatasource;
  final DateTime Function() clock;

  ZikrRepositoryImpl({
    required this.localDatasource,
    DateTime Function()? clock,
  }) : clock = clock ?? DateTime.now;

  @override
  Future<List<ZikrEntity>> getAllZikrs() async {
    final models = await localDatasource.getAllZikrs();
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<List<ZikrEntity>> getCustomZikrs() async {
    final models = await localDatasource.getCustomZikrs();
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<List<ZikrEntity>> getDefaultZikrs() async {
    final models = await localDatasource.getDefaultZikrs();
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<ZikrEntity?> getZikrById(String id) async {
    final model = await localDatasource.getZikrById(id);
    return model?.toEntity();
  }

  @override
  Future<void> addCustomZikr(ZikrEntity zikr) async {
    final model = ZikrModel.fromEntity(zikr);
    await localDatasource.saveZikr(model);
  }

  @override
  Future<void> updateZikrCount(String id, int newCount) async {
    await localDatasource.updateZikrCount(id, newCount);
  }

  @override
  Future<void> deleteCustomZikr(String id) async {
    await localDatasource.deleteZikr(id);
  }

  @override
  Future<void> incrementCount(String zikrId) async {
    await localDatasource.incrementCount(zikrId);
  }

  @override
  Future<void> undoLastIncrement(String zikrId) async {
    await localDatasource.undoLastIncrement(zikrId);
  }

  @override
  Future<void> resetCount(String zikrId) async {
    await localDatasource.resetCount(zikrId);
  }

  @override
  Future<void> setCount(String zikrId, int count) async {
    await localDatasource.setCount(zikrId, count);
  }

  @override
  Future<void> updateTarget(String zikrId, int newTarget) async {
    await localDatasource.updateTarget(zikrId, newTarget);
  }

  @override
  Future<int> getTodayTotalDhikr() async {
    final now = clock();
    final todayStr = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    final history = await localDatasource.getHistory();
    int total = 0;
    for (final h in history) {
      if (h.date == todayStr) {
        total += h.count;
      }
    }
    return total;
  }

  @override
  Future<int> getDailyGoal() async {
    return 0; // 0 represents no goal set
  }

  @override
  Future<double> getDailyGoalPercentage() async {
    final todayTotal = await getTodayTotalDhikr();
    final dailyGoal = await getDailyGoal();
    if (dailyGoal <= 0) return 0.0;
    final pct = (todayTotal / dailyGoal) * 100;
    return pct.clamp(0.0, 100.0);
  }

  @override
  Future<int> getStreakDays() async {
    final history = await localDatasource.getHistory();
    if (history.isEmpty) return 0;

    final dates = history.map((h) => h.date).toSet().toList();
    dates.sort((a, b) => b.compareTo(a));

    final now = clock();
    final todayStr = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    final yesterday = now.subtract(const Duration(days: 1));
    final yesterdayStr = '${yesterday.year}-${yesterday.month.toString().padLeft(2, '0')}-${yesterday.day.toString().padLeft(2, '0')}';

    if (!dates.contains(todayStr) && !dates.contains(yesterdayStr)) {
      return 0;
    }

    int streak = 0;
    DateTime checkDate = dates.contains(todayStr) ? now : yesterday;

    while (true) {
      final dateStr = '${checkDate.year}-${checkDate.month.toString().padLeft(2, '0')}-${checkDate.day.toString().padLeft(2, '0')}';
      if (dates.contains(dateStr)) {
        streak++;
        checkDate = checkDate.subtract(const Duration(days: 1));
      } else {
        break;
      }
    }

    return streak;
  }

  @override
  Future<int> getAllTimeTotalDhikr() async {
    final history = await localDatasource.getHistory();
    int historySum = 0;
    for (final h in history) {
      historySum += h.count;
    }
    return historySum;
  }

  @override
  Future<List<ZikrHistoryEntity>> getAllHistory() async {
    final models = await localDatasource.getHistory();
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<List<ZikrHistoryEntity>> getHistoryForDate(DateTime date) async {
    final dateStr = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    final all = await getAllHistory();
    return all.where((h) => h.date == dateStr).toList();
  }

  @override
  Future<List<ZikrHistoryEntity>> getHistoryForZikr(String zikrId) async {
    final all = await getAllHistory();
    return all.where((h) => h.zikrId == zikrId).toList();
  }

  @override
  Future<List<ZikrReminderEntity>> getReminders() async {
    final models = await localDatasource.getReminders();
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<void> addReminder(ZikrReminderEntity reminder) async {
    final model = ZikrReminderModel.fromEntity(reminder);
    await localDatasource.saveReminder(model);
  }

  @override
  Future<void> updateReminder(ZikrReminderEntity reminder) async {
    final model = ZikrReminderModel.fromEntity(reminder);
    await localDatasource.saveReminder(model);
  }

  @override
  Future<void> deleteReminder(String id) async {
    await localDatasource.deleteReminder(id);
  }

  @override
  Future<void> toggleReminder(String id, bool enabled) async {
    await localDatasource.toggleReminder(id, enabled);
  }
}
