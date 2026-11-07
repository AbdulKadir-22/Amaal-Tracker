import 'package:flutter_test/flutter_test.dart';
import 'package:amaal_tracker/features/zikr/data/datasources/zikr_local_datasource.dart';
import 'package:amaal_tracker/features/zikr/data/models/zikr_history_model.dart';
import 'package:amaal_tracker/features/zikr/data/models/zikr_model.dart';
import 'package:amaal_tracker/features/zikr/data/models/zikr_reminder_model.dart';
import 'package:amaal_tracker/features/zikr/data/repositories/zikr_repository_impl.dart';

class FakeZikrLocalDatasource implements ZikrLocalDatasource {
  final Map<String, ZikrModel> zikrs = {};
  final List<ZikrHistoryModel> history = [];
  final Map<String, ZikrReminderModel> reminders = {};
  DateTime now = DateTime(2026, 11, 7, 10, 0);

  String _formatDate(DateTime dt) =>
      '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';

  @override
  Future<List<ZikrModel>> getAllZikrs() async => zikrs.values.toList();

  @override
  Future<List<ZikrModel>> getCustomZikrs() async =>
      zikrs.values.where((z) => z.isCustom).toList();

  @override
  Future<List<ZikrModel>> getDefaultZikrs() async =>
      zikrs.values.where((z) => !z.isCustom).toList();

  @override
  Future<ZikrModel?> getZikrById(String id) async => zikrs[id];

  @override
  Future<void> saveZikr(ZikrModel zikr) async {
    zikrs[zikr.id] = zikr;
  }

  @override
  Future<void> updateZikrCount(String id, int newCount) async {
    final z = zikrs[id];
    if (z != null) {
      zikrs[id] = ZikrModel(
        id: z.id,
        title: z.title,
        arabic: z.arabic,
        translation: z.translation,
        targetCount: z.targetCount,
        currentCount: newCount < 0 ? 0 : newCount,
        reminderTime: z.reminderTime,
        repeatDays: z.repeatDays,
        reminderLabel: z.reminderLabel,
        createdAt: z.createdAt,
        isCustom: z.isCustom,
      );
    }
  }

  @override
  Future<void> incrementCount(String zikrId) async {
    final z = zikrs[zikrId];
    if (z != null) {
      final newCount = z.currentCount + 1;
      await updateZikrCount(zikrId, newCount);

      final historyId = '${zikrId}_${now.millisecondsSinceEpoch}_${history.length}';
      history.add(ZikrHistoryModel(
        id: historyId,
        zikrId: zikrId,
        title: z.title,
        arabic: z.arabic,
        count: 1,
        targetCount: z.targetCount,
        timestamp: now,
        date: _formatDate(now),
      ));
    }
  }

  @override
  Future<void> undoLastIncrement(String zikrId) async {
    final z = zikrs[zikrId];
    if (z != null && z.currentCount > 0) {
      await updateZikrCount(zikrId, z.currentCount - 1);
      final todayDate = _formatDate(now);
      final index = history.lastIndexWhere(
          (h) => h.zikrId == zikrId && h.date == todayDate);
      if (index != -1) {
        history.removeAt(index);
      }
    }
  }

  @override
  Future<void> resetCount(String zikrId) async {
    await updateZikrCount(zikrId, 0);
  }

  @override
  Future<void> setCount(String zikrId, int count) async {
    final z = zikrs[zikrId];
    if (z != null) {
      final diff = count - z.currentCount;
      if (diff == 0) return;
      await updateZikrCount(zikrId, count);

      final historyId = '${zikrId}_${now.millisecondsSinceEpoch}_${history.length}';
      history.add(ZikrHistoryModel(
        id: historyId,
        zikrId: zikrId,
        title: z.title,
        arabic: z.arabic,
        count: diff,
        targetCount: z.targetCount,
        timestamp: now,
        date: _formatDate(now),
      ));
    }
  }

  @override
  Future<void> updateTarget(String zikrId, int newTarget) async {
    final z = zikrs[zikrId];
    if (z != null) {
      zikrs[zikrId] = ZikrModel(
        id: z.id,
        title: z.title,
        arabic: z.arabic,
        translation: z.translation,
        targetCount: newTarget,
        currentCount: z.currentCount,
        reminderTime: z.reminderTime,
        repeatDays: z.repeatDays,
        reminderLabel: z.reminderLabel,
        createdAt: z.createdAt,
        isCustom: z.isCustom,
      );
    }
  }

  @override
  Future<void> deleteZikr(String id) async {
    zikrs.remove(id);
    reminders.removeWhere((_, r) => r.zikrId == id);
  }

  @override
  Future<List<ZikrHistoryModel>> getHistory() async {
    return List.from(history);
  }

  @override
  Future<void> saveHistory(ZikrHistoryModel h) async {
    history.add(h);
  }

  @override
  Future<List<ZikrReminderModel>> getReminders() async =>
      reminders.values.toList();

  @override
  Future<void> saveReminder(ZikrReminderModel r) async {
    reminders[r.id] = r;
  }

  @override
  Future<void> deleteReminder(String id) async {
    reminders.remove(id);
  }

  @override
  Future<void> toggleReminder(String id, bool enabled) async {
    final r = reminders[id];
    if (r != null) {
      reminders[id] = ZikrReminderModel(
        id: r.id,
        zikrId: r.zikrId,
        title: r.title,
        description: r.description,
        time: r.time,
        repeatDays: r.repeatDays,
        label: r.label,
        enabled: enabled,
        iconName: r.iconName,
      );
    }
  }
}

void main() {
  group('Zikr Counting & Rollover Unit Tests', () {
    late FakeZikrLocalDatasource datasource;
    late ZikrRepositoryImpl repository;

    setUp(() {
      datasource = FakeZikrLocalDatasource();
      repository = ZikrRepositoryImpl(
        localDatasource: datasource,
        clock: () => datasource.now,
      );

      // Seed test zikrs
      datasource.zikrs['zikr_1'] = ZikrModel(
        id: 'zikr_1',
        title: 'SubhanAllah',
        arabic: 'سُبْحَانَ ٱللَّٰهِ',
        translation: 'Glory be to Allah',
        targetCount: 33,
        currentCount: 0,
        createdAt: DateTime(2026, 11, 7),
        isCustom: false,
      );

      datasource.zikrs['zikr_2'] = ZikrModel(
        id: 'zikr_2',
        title: 'Alhamdulillah',
        arabic: 'ٱلْحَمْدُ لِلَّٰهِ',
        translation: 'Praise be to Allah',
        targetCount: 33,
        currentCount: 0,
        createdAt: DateTime(2026, 11, 7),
        isCustom: false,
      );
    });

    test('increment once -> today +1 and all-time +1 (no 2x inflation)', () async {
      await repository.incrementCount('zikr_1');

      final todayTotal = await repository.getTodayTotalDhikr();
      final allTimeTotal = await repository.getAllTimeTotalDhikr();

      expect(todayTotal, 1);
      expect(allTimeTotal, 1); // Not 2!
    });

    test('multi-zikr counting accumulates accurately in todayTotal and allTimeTotal', () async {
      // 5 SubhanAllah
      for (int i = 0; i < 5; i++) {
        await repository.incrementCount('zikr_1');
      }
      // 3 Alhamdulillah
      for (int i = 0; i < 3; i++) {
        await repository.incrementCount('zikr_2');
      }

      final todayTotal = await repository.getTodayTotalDhikr();
      final allTimeTotal = await repository.getAllTimeTotalDhikr();

      expect(todayTotal, 8);
      expect(allTimeTotal, 8);
    });

    test('past days history is preserved and midnight rollover shows 0 for today', () async {
      // Count 10 times on day 1
      for (int i = 0; i < 10; i++) {
        await repository.incrementCount('zikr_1');
      }

      expect(await repository.getTodayTotalDhikr(), 10);
      expect(await repository.getAllTimeTotalDhikr(), 10);

      // Advance clock past midnight to day 2 (November 8, 2026)
      datasource.now = DateTime(2026, 11, 8, 0, 5);

      // Now today should show 0, while all-time preserves all 10
      final day2Today = await repository.getTodayTotalDhikr();
      final day2AllTime = await repository.getAllTimeTotalDhikr();

      expect(day2Today, 0);
      expect(day2AllTime, 10);

      // Counting 3 on day 2
      for (int i = 0; i < 3; i++) {
        await repository.incrementCount('zikr_1');
      }

      expect(await repository.getTodayTotalDhikr(), 3);
      expect(await repository.getAllTimeTotalDhikr(), 13);
    });

    test('deleting a zikr cascade deletes its reminders', () async {
      final reminder = ZikrReminderModel(
        id: 'rem_1',
        zikrId: 'zikr_1',
        title: 'Morning Reminder',
        time: '07:00 AM',
        repeatDays: const ['Mon', 'Tue'],
        enabled: true,
      );
      await datasource.saveReminder(reminder);

      expect((await repository.getReminders()).length, 1);

      await repository.deleteCustomZikr('zikr_1');

      expect((await repository.getReminders()).length, 0);
    });
  });
}
