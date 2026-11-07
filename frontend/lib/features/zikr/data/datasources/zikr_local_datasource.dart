import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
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
  Future<void> deleteReminder(String id);
  Future<void> toggleReminder(String id, bool enabled);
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

  String _formatDate(DateTime dt) {
    return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
  }

  Future<void> syncTodayCountsWithHistory() async {
    try {
      final now = DateTime.now();
      final todayStr = _formatDate(now);
      final zikrs = zikrBox.values.toList();
      final history = historyBox.values.where((h) => h.date == todayStr).toList();

      final todayCountsByZikr = <String, int>{};
      for (final h in history) {
        todayCountsByZikr[h.zikrId] = (todayCountsByZikr[h.zikrId] ?? 0) + h.count;
      }

      for (final z in zikrs) {
        final expectedCount = todayCountsByZikr[z.id] ?? 0;
        if (z.currentCount != expectedCount) {
          final updated = ZikrModel(
            id: z.id,
            title: z.title,
            arabic: z.arabic,
            translation: z.translation,
            targetCount: z.targetCount,
            currentCount: expectedCount < 0 ? 0 : expectedCount,
            reminderTime: z.reminderTime,
            repeatDays: z.repeatDays,
            reminderLabel: z.reminderLabel,
            createdAt: z.createdAt,
            isCustom: z.isCustom,
          );
          await zikrBox.put(z.id, updated);
        }
      }
    } catch (e) {
      debugPrint('Error syncing today counts with history: $e');
    }
  }

  @override
  Future<List<ZikrModel>> getAllZikrs() async {
    try {
      final box = zikrBox;
      if (box.isEmpty) {
        await _seedInitialZikrs();
      }
      await syncTodayCountsWithHistory();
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
      ZikrModel(
        id: 'default_subhanallah',
        title: 'SubhanAllah',
        arabic: 'سُبْحَانَ ٱللَّٰهِ',
        translation: 'Glory be to Allah',
        targetCount: 0,
        currentCount: 0,
        createdAt: DateTime.now(),
        isCustom: false,
      ),
      ZikrModel(
        id: 'default_alhamdulillah',
        title: 'Alhamdulillah',
        arabic: 'ٱلْحَمْدُ لِلَّٰهِ',
        translation: 'Praise be to Allah',
        targetCount: 0,
        currentCount: 0,
        createdAt: DateTime.now(),
        isCustom: false,
      ),
      ZikrModel(
        id: 'default_allahuakbar',
        title: 'Allahu Akbar',
        arabic: 'ٱللَّٰهُ أَكْبَرُ',
        translation: 'Allah is the Greatest',
        targetCount: 0,
        currentCount: 0,
        createdAt: DateTime.now(),
        isCustom: false,
      ),
      ZikrModel(
        id: 'default_lailahaillallah',
        title: 'La ilaha illallah',
        arabic: 'لَا إِلَٰهَ إِلَّا ٱللَّٰهُ',
        translation: 'There is no deity except Allah',
        targetCount: 0,
        currentCount: 0,
        createdAt: DateTime.now(),
        isCustom: false,
      ),
    ];

    for (final item in seedData) {
      await zikrBox.put(item.id, item);
    }
  }

  Future<void> _seedInitialHistory() async {
    // Start with empty history log
  }

  Future<void> _seedInitialReminders() async {
    const dailyDays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const weekdayDays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'];

    final seedReminders = [
      const ZikrReminderModel(
        id: 'rem_morning',
        zikrId: 'default_subhanallah',
        title: 'Morning Dhikr',
        description: 'Start your day with remembrance',
        time: '07:00 AM',
        repeatDays: dailyDays,
        label: 'Daily',
        enabled: true,
        iconName: 'sun_horizon',
      ),
      const ZikrReminderModel(
        id: 'rem_evening',
        zikrId: 'default_alhamdulillah',
        title: 'Evening Dhikr',
        description: 'End your day with gratitude',
        time: '06:30 PM',
        repeatDays: dailyDays,
        label: 'Daily',
        enabled: true,
        iconName: 'sun',
      ),
      const ZikrReminderModel(
        id: 'rem_after_fajr',
        zikrId: 'default_allahuakbar',
        title: 'After Fajr',
        description: 'Dhikr after Fajr prayer',
        time: '05:45 AM',
        repeatDays: dailyDays,
        label: 'Daily',
        enabled: true,
        iconName: 'pray',
      ),
      const ZikrReminderModel(
        id: 'rem_before_sleep',
        zikrId: 'default_lailahaillallah',
        title: 'Before Sleep',
        description: 'Dhikr before going to sleep',
        time: '10:30 PM',
        repeatDays: dailyDays,
        label: 'Daily',
        enabled: true,
        iconName: 'moon',
      ),
      const ZikrReminderModel(
        id: 'rem_daily_adhkar',
        zikrId: 'seed_astaghfirullah',
        title: 'Daily Adhkar',
        description: 'General daily adhkar reminder',
        time: '08:00 AM',
        repeatDays: weekdayDays,
        label: 'Weekdays',
        enabled: false,
        iconName: 'book',
      ),
      const ZikrReminderModel(
        id: 'rem_protection',
        zikrId: 'seed_hasbiyallah',
        title: 'Protection Dhikr',
        description: 'Seek protection throughout the day',
        time: '09:00 AM',
        repeatDays: dailyDays,
        label: 'Daily',
        enabled: true,
        iconName: 'shield',
      ),
    ];

    for (final item in seedReminders) {
      await reminderBox.put(item.id, item);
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

      final historyId = '${zikrId}_${DateTime.now().millisecondsSinceEpoch}';
      final history = ZikrHistoryModel(
        id: historyId,
        zikrId: zikrId,
        title: zikr.title,
        arabic: zikr.arabic,
        count: 1, // Fix: Each tap is exactly 1
        targetCount: zikr.targetCount,
        timestamp: DateTime.now(),
        date: _formatDate(DateTime.now()),
      );
      await saveHistory(history);
    }
  }

  @override
  Future<void> undoLastIncrement(String zikrId) async {
    final zikr = zikrBox.get(zikrId);
    if (zikr != null && zikr.currentCount > 0) {
      await updateZikrCount(zikrId, zikr.currentCount - 1);

      final todayDate = _formatDate(DateTime.now());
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
      final diff = count - zikr.currentCount;
      if (diff == 0) return;

      await updateZikrCount(zikrId, count);

      final historyId = '${zikrId}_${DateTime.now().millisecondsSinceEpoch}';
      final history = ZikrHistoryModel(
        id: historyId,
        zikrId: zikrId,
        title: zikr.title,
        arabic: zikr.arabic,
        count: diff, // Fix: Record the actual difference, not the absolute total
        targetCount: zikr.targetCount,
        timestamp: DateTime.now(),
        date: _formatDate(DateTime.now()),
      );
      await saveHistory(history);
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
      // Cascade delete any reminders linked to this zikr
      final box = reminderBox;
      final linkedReminders = box.values.where((r) => r.zikrId == id).toList();
      for (final rem in linkedReminders) {
        await box.delete(rem.id);
      }
    } catch (e) {
      debugPrint('Error deleting zikr from Hive: $e');
    }
  }

  @override
  Future<List<ZikrHistoryModel>> getHistory() async {
    try {
      final box = historyBox;
      if (box.isEmpty) {
        await _seedInitialHistory();
      }

      await _runOneTimeHistorySanitizationIfNeeded();

      final list = box.values.toList();
      list.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      return list;
    } catch (e) {
      debugPrint('Error loading zikr history from Hive: $e');
      return [];
    }
  }

  Future<void> _runOneTimeHistorySanitizationIfNeeded() async {
    try {
      const migrationKey = 'has_sanitized_zikr_history_v2';
      final prefs = await SharedPreferences.getInstance();
      if (prefs.getBool(migrationKey) == true) return;

      final box = historyBox;
      final entries = box.values.toList();
      for (final h in entries) {
        // Fix legacy bugs where count was erroneously saved as an inflated number (>1000 for single tap)
        if (h.count > 1000) {
          final sanitized = ZikrHistoryModel(
            id: h.id,
            zikrId: h.zikrId,
            title: h.title,
            arabic: h.arabic,
            count: 1,
            targetCount: h.targetCount,
            timestamp: h.timestamp,
            date: h.date,
          );
          await box.put(h.id, sanitized);
        }
      }
      await prefs.setBool(migrationKey, true);
    } catch (e) {
      debugPrint('Error running zikr history sanitization: $e');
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
      final box = reminderBox;
      if (box.isEmpty) {
        await _seedInitialReminders();
      }
      return box.values.toList();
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

  @override
  Future<void> deleteReminder(String id) async {
    try {
      await reminderBox.delete(id);
    } catch (e) {
      debugPrint('Error deleting zikr reminder from Hive: $e');
    }
  }

  @override
  Future<void> toggleReminder(String id, bool enabled) async {
    try {
      final rem = reminderBox.get(id);
      if (rem != null) {
        final updated = ZikrReminderModel(
          id: rem.id,
          zikrId: rem.zikrId,
          title: rem.title,
          description: rem.description,
          time: rem.time,
          repeatDays: rem.repeatDays,
          label: rem.label,
          enabled: enabled,
          iconName: rem.iconName,
        );
        await reminderBox.put(id, updated);
      }
    } catch (e) {
      debugPrint('Error toggling zikr reminder in Hive: $e');
    }
  }
}
