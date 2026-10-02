import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../../../constants/storage/storage_keys.dart';
import '../models/zikr_history_model.dart';
import '../models/zikr_model.dart';
import '../models/zikr_reminder_model.dart';

abstract class ZikrLocalDatasource {
  Future<List<ZikrModel>> getAllZikrs();
  Future<List<ZikrModel>> getCustomZikrs();
  Future<List<ZikrModel>> getDefaultZikrs();
  Future<ZikrModel?> getZikrById(String id);

  Future<void> saveZikr(ZikrModel zikr);
  Future<void> updateZikrCount(String id, int newCount);
  Future<void> deleteZikr(String id);

  Future<void> incrementCount(String zikrId);
  Future<void> undoLastIncrement(String zikrId);
  Future<void> resetCount(String zikrId);
  Future<void> setCount(String zikrId, int count);
  Future<void> updateTarget(String zikrId, int newTarget);

  Future<List<ZikrHistoryModel>> getHistory();
  Future<void> saveHistory(ZikrHistoryModel history);
  Future<List<ZikrReminderModel>> getReminders();
  Future<void> saveReminder(ZikrReminderModel reminder);
}

class ZikrLocalDatasourceImpl implements ZikrLocalDatasource {
  Box<ZikrModel>? _zikrBox;
  Box<ZikrHistoryModel>? _historyBox;
  Box<ZikrReminderModel>? _reminderBox;

  Box<ZikrModel> get zikrBox {
    _zikrBox ??= Hive.box<ZikrModel>(StorageKeys.zikrBox);
    return _zikrBox!;
  }

  Box<ZikrHistoryModel> get historyBox {
    _historyBox ??= Hive.box<ZikrHistoryModel>(StorageKeys.zikrHistoryBox);
    return _historyBox!;
  }

  Box<ZikrReminderModel> get reminderBox {
    _reminderBox ??= Hive.box<ZikrReminderModel>(StorageKeys.zikrReminderBox);
    return _reminderBox!;
  }

  String _formatTodayDate() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  @override
  Future<List<ZikrModel>> getAllZikrs() async {
    try {
      final box = zikrBox;
      if (box.isEmpty) {
        await _seedInitialZikrs();
      }
      return box.values.toList();
    } catch (e) {
      debugPrint('Error loading all zikrs from Hive: $e');
      return [];
    }
  }

  @override
  Future<List<ZikrModel>> getCustomZikrs() async {
    final all = await getAllZikrs();
    return all.where((z) => z.isCustom).toList();
  }

  @override
  Future<List<ZikrModel>> getDefaultZikrs() async {
    final all = await getAllZikrs();
    return all.where((z) => !z.isCustom).toList();
  }

  @override
  Future<ZikrModel?> getZikrById(String id) async {
    final all = await getAllZikrs();
    try {
      return all.firstWhere((z) => z.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<void> _seedInitialZikrs() async {
    final seedData = [
      // Default Dhikrs
      ZikrModel(
        id: 'default_subhanallah',
        title: 'SubhanAllah',
        arabic: 'سُبْحَانَ ٱللَّٰهِ',
        translation: 'Glory be to Allah',
        targetCount: 100,
        currentCount: 45,
        createdAt: DateTime.now(),
        isCustom: false,
      ),
      ZikrModel(
        id: 'default_alhamdulillah',
        title: 'Alhamdulillah',
        arabic: 'ٱلْحَمْدُ لِلَّٰهِ',
        translation: 'Praise be to Allah',
        targetCount: 100,
        currentCount: 33,
        createdAt: DateTime.now(),
        isCustom: false,
      ),
      ZikrModel(
        id: 'default_allahuakbar',
        title: 'Allahu Akbar',
        arabic: 'ٱللَّٰهُ أَكْبَرُ',
        translation: 'Allah is the Greatest',
        targetCount: 100,
        currentCount: 33,
        createdAt: DateTime.now(),
        isCustom: false,
      ),
      ZikrModel(
        id: 'default_lailahaillallah',
        title: 'La ilaha illallah',
        arabic: 'لَا إِلَٰهَ إِلَّا ٱللَّٰهُ',
        translation: 'There is no deity except Allah',
        targetCount: 100,
        currentCount: 100,
        createdAt: DateTime.now(),
        isCustom: false,
      ),

      // Custom Dhikrs
      ZikrModel(
        id: 'seed_astaghfirullah',
        title: 'Astaghfirullah',
        arabic: 'أَسْتَغْفِرُ ٱللَّٰه',
        translation: 'I seek forgiveness from Allah',
        targetCount: 1000,
        currentCount: 300,
        createdAt: DateTime.now().subtract(const Duration(days: 5)),
        isCustom: true,
      ),
      ZikrModel(
        id: 'seed_hasbiyallah',
        title: 'Hasbiyal lahu la ilaha illa Huwa',
        arabic: 'حَسْبِيَ اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ',
        translation: 'Allah is sufficient for me. There is no deity except Him',
        targetCount: 500,
        currentCount: 150,
        createdAt: DateTime.now().subtract(const Duration(days: 3)),
        isCustom: true,
      ),
      ZikrModel(
        id: 'seed_ya_allah',
        title: 'Ya Allah, guide me',
        arabic: 'يَا أَللَّهُ اهْدِنِي',
        translation: 'O Allah, guide me',
        targetCount: 100,
        currentCount: 45,
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
        isCustom: true,
      ),
    ];

    for (final item in seedData) {
      await zikrBox.put(item.id, item);
    }
  }

  @override
  Future<void> saveZikr(ZikrModel zikr) async {
    try {
      await zikrBox.put(zikr.id, zikr);
    } catch (e) {
      debugPrint('Error saving zikr to Hive: $e');
    }
  }

  @override
  Future<void> updateZikrCount(String id, int newCount) async {
    try {
      final zikr = zikrBox.get(id);
      if (zikr != null) {
        final updated = ZikrModel(
          id: zikr.id,
          title: zikr.title,
          arabic: zikr.arabic,
          translation: zikr.translation,
          targetCount: zikr.targetCount,
          currentCount: newCount < 0 ? 0 : newCount,
          reminderTime: zikr.reminderTime,
          repeatDays: zikr.repeatDays,
          reminderLabel: zikr.reminderLabel,
          createdAt: zikr.createdAt,
          isCustom: zikr.isCustom,
        );
        await zikrBox.put(id, updated);
      }
    } catch (e) {
      debugPrint('Error updating zikr count in Hive: $e');
    }
  }

  @override
  Future<void> incrementCount(String zikrId) async {
    final zikr = zikrBox.get(zikrId);
    if (zikr != null) {
      final newCount = zikr.currentCount + 1;
      await updateZikrCount(zikrId, newCount);

      // Log history entry for today
      final historyId = '${zikrId}_${DateTime.now().millisecondsSinceEpoch}';
      final history = ZikrHistoryModel(
        id: historyId,
        zikrId: zikrId,
        count: 1,
        timestamp: DateTime.now(),
        date: _formatTodayDate(),
      );
      await saveHistory(history);
    }
  }

  @override
  Future<void> undoLastIncrement(String zikrId) async {
    final zikr = zikrBox.get(zikrId);
    if (zikr != null && zikr.currentCount > 0) {
      await updateZikrCount(zikrId, zikr.currentCount - 1);

      // Find and remove the latest history entry for this zikr today
      final todayDate = _formatTodayDate();
      final historyList = historyBox.values
          .where((h) => h.zikrId == zikrId && h.date == todayDate)
          .toList();
      if (historyList.isNotEmpty) {
        historyList.sort((a, b) => b.timestamp.compareTo(a.timestamp));
        await historyBox.delete(historyList.first.id);
      }
    }
  }

  @override
  Future<void> resetCount(String zikrId) async {
    await updateZikrCount(zikrId, 0);
  }

  @override
  Future<void> setCount(String zikrId, int count) async {
    final zikr = zikrBox.get(zikrId);
    if (zikr != null) {
      final added = count - zikr.currentCount;
      await updateZikrCount(zikrId, count);

      if (added > 0) {
        final historyId = '${zikrId}_${DateTime.now().millisecondsSinceEpoch}';
        final history = ZikrHistoryModel(
          id: historyId,
          zikrId: zikrId,
          count: added,
          timestamp: DateTime.now(),
          date: _formatTodayDate(),
        );
        await saveHistory(history);
      }
    }
  }

  @override
  Future<void> updateTarget(String zikrId, int newTarget) async {
    final zikr = zikrBox.get(zikrId);
    if (zikr != null && newTarget > 0) {
      final updated = ZikrModel(
        id: zikr.id,
        title: zikr.title,
        arabic: zikr.arabic,
        translation: zikr.translation,
        targetCount: newTarget,
        currentCount: zikr.currentCount,
        reminderTime: zikr.reminderTime,
        repeatDays: zikr.repeatDays,
        reminderLabel: zikr.reminderLabel,
        createdAt: zikr.createdAt,
        isCustom: zikr.isCustom,
      );
      await zikrBox.put(zikrId, updated);
    }
  }

  @override
  Future<void> deleteZikr(String id) async {
    try {
      await zikrBox.delete(id);
    } catch (e) {
      debugPrint('Error deleting zikr from Hive: $e');
    }
  }

  @override
  Future<List<ZikrHistoryModel>> getHistory() async {
    try {
      return historyBox.values.toList();
    } catch (e) {
      debugPrint('Error loading zikr history from Hive: $e');
      return [];
    }
  }

  @override
  Future<void> saveHistory(ZikrHistoryModel history) async {
    try {
      await historyBox.put(history.id, history);
    } catch (e) {
      debugPrint('Error saving zikr history to Hive: $e');
    }
  }

  @override
  Future<List<ZikrReminderModel>> getReminders() async {
    try {
      return reminderBox.values.toList();
    } catch (e) {
      debugPrint('Error loading zikr reminders from Hive: $e');
      return [];
    }
  }

  @override
  Future<void> saveReminder(ZikrReminderModel reminder) async {
    try {
      await reminderBox.put(reminder.id, reminder);
    } catch (e) {
      debugPrint('Error saving zikr reminder to Hive: $e');
    }
  }
}
