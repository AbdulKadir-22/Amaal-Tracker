import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../constants/storage/storage_keys.dart';
import '../models/notification_model.dart';
import '../models/scheduled_notification_ledger_model.dart';

abstract class NotificationLocalDataSource {
  Future<List<NotificationModel>> getNotifications();
  Stream<List<NotificationModel>> watchNotifications();
  Future<void> saveNotification(NotificationModel model);
  Future<void> saveNotifications(List<NotificationModel> models);
  Future<void> markAsRead(String id);
  Future<void> markAllAsRead();
  Future<void> deleteNotification(String id);
  Future<void> clearAll();
  Future<int> getUnreadCount();

  // Ledger operations
  Future<void> recordScheduledInLedger(ScheduledNotificationLedgerModel entry);
  Future<void> recordScheduledBatchInLedger(List<ScheduledNotificationLedgerModel> entries);
  Future<void> removeLedgerEntry(int notificationId);
  Future<void> removeLedgerEntries(Iterable<int> notificationIds);
  Future<void> clearLedger();
  Future<List<ScheduledNotificationLedgerModel>> getPendingLedgerEntries();
  Future<List<NotificationModel>> materializeFiredLedgerEntries(DateTime now);

  // Migration
  Future<void> migrateAndCleanSeededNotifications();
}

class NotificationLocalDataSourceImpl implements NotificationLocalDataSource {
  static const int maxRetentionCount = 200;
  final SharedPreferences? _prefs;

  NotificationLocalDataSourceImpl([this._prefs]);

  Box<NotificationModel>? get _box {
    if (!Hive.isBoxOpen(StorageKeys.notificationsBox)) return null;
    return Hive.box<NotificationModel>(StorageKeys.notificationsBox);
  }

  Box<ScheduledNotificationLedgerModel>? get _ledgerBox {
    if (!Hive.isBoxOpen(StorageKeys.scheduledLedgerBox)) return null;
    return Hive.box<ScheduledNotificationLedgerModel>(StorageKeys.scheduledLedgerBox);
  }

  @override
  Stream<List<NotificationModel>> watchNotifications() async* {
    final box = _box;
    if (box != null) {
      yield await getNotifications();
      yield* box.watch().asyncMap((_) => getNotifications());
    } else {
      yield [];
    }
  }

  @override
  Future<void> migrateAndCleanSeededNotifications() async {
    try {
      final prefs = _prefs ?? await SharedPreferences.getInstance();
      final alreadyMigrated = prefs.getBool(StorageKeys.notificationsSeedMigratedV1) ?? false;
      if (alreadyMigrated) return;

      final box = _box;
      if (box == null) return;

      // Identify seeded/fake items:
      // 1. Fixed seeded IDs: 'welcome_announcement_1', 'update_version_1'
      // 2. Synthetic historical Salah/report items created by old reconcileDeliveredHistory:
      final keysToDelete = <dynamic>[];
      for (final key in box.keys) {
        final keyStr = key.toString();
        if (keyStr == 'welcome_announcement_1' || keyStr == 'update_version_1') {
          keysToDelete.add(key);
          continue;
        }

        final item = box.get(key);
        if (item != null) {
          final isOldReconciledSalah = keyStr.startsWith('salah_') &&
              (item.body.contains("Prayer is better than sleep") ||
                  item.body.contains("Pause your day and remember Allah") ||
                  item.body.contains("Guard your prayers strictly") ||
                  item.body.contains("Strengthen your connection with Allah") ||
                  item.body.contains("End your day in worship"));
          final isOldReconciledReport = keyStr.startsWith('report_daily_') &&
              item.body.contains("Check how your day went in Amaal Tracker");

          if (isOldReconciledSalah || isOldReconciledReport) {
            keysToDelete.add(key);
          }
        }
      }

      if (keysToDelete.isNotEmpty) {
        await box.deleteAll(keysToDelete);
        debugPrint('Cleaned up ${keysToDelete.length} seeded notifications');
      }

      await prefs.setBool(StorageKeys.notificationsSeedMigratedV1, true);
    } catch (e) {
      debugPrint('Error migrating seeded notifications: $e');
    }
  }

  @override
  Future<List<NotificationModel>> getNotifications() async {
    try {
      final box = _box;
      if (box == null) return [];
      final list = box.values.toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    } catch (e) {
      debugPrint('Error getting notifications from Hive: $e');
      return [];
    }
  }

  @override
  Future<void> saveNotification(NotificationModel model) async {
    try {
      final box = _box;
      if (box == null) return;
      await box.put(model.id, model);
      await _pruneOldEntries();
    } catch (e) {
      debugPrint('Error saving notification to Hive: $e');
    }
  }

  @override
  Future<void> saveNotifications(List<NotificationModel> models) async {
    try {
      final box = _box;
      if (box == null) return;
      final entries = {for (final m in models) m.id: m};
      await box.putAll(entries);
      await _pruneOldEntries();
    } catch (e) {
      debugPrint('Error batch saving notifications: $e');
    }
  }

  @override
  Future<void> markAsRead(String id) async {
    try {
      final box = _box;
      if (box == null) return;
      final item = box.get(id);
      if (item != null && !item.isRead) {
        final updated = NotificationModel(
          id: item.id,
          title: item.title,
          body: item.body,
          categoryIndex: item.categoryIndex,
          subtypeIndex: item.subtypeIndex,
          createdAt: item.createdAt,
          scheduledFor: item.scheduledFor,
          isRead: true,
          route: item.route,
          payloadJson: item.payloadJson,
        );
        await box.put(id, updated);
      }
    } catch (e) {
      debugPrint('Error marking notification as read: $e');
    }
  }

  @override
  Future<void> markAllAsRead() async {
    try {
      final box = _box;
      if (box == null) return;
      final updates = <String, NotificationModel>{};
      for (final item in box.values) {
        if (!item.isRead) {
          updates[item.id] = NotificationModel(
            id: item.id,
            title: item.title,
            body: item.body,
            categoryIndex: item.categoryIndex,
            subtypeIndex: item.subtypeIndex,
            createdAt: item.createdAt,
            scheduledFor: item.scheduledFor,
            isRead: true,
            route: item.route,
            payloadJson: item.payloadJson,
          );
        }
      }
      if (updates.isNotEmpty) {
        await box.putAll(updates);
      }
    } catch (e) {
      debugPrint('Error marking all notifications as read: $e');
    }
  }

  @override
  Future<void> deleteNotification(String id) async {
    try {
      final box = _box;
      if (box == null) return;
      await box.delete(id);
    } catch (e) {
      debugPrint('Error deleting notification $id: $e');
    }
  }

  @override
  Future<void> clearAll() async {
    try {
      final box = _box;
      if (box == null) return;
      await box.clear();
    } catch (e) {
      debugPrint('Error clearing notifications: $e');
    }
  }

  @override
  Future<int> getUnreadCount() async {
    try {
      final box = _box;
      if (box == null) return 0;
      return box.values.where((item) => !item.isRead).length;
    } catch (e) {
      debugPrint('Error calculating unread notification count: $e');
      return 0;
    }
  }

  // --- Scheduled Notification Ledger Implementation ---

  @override
  Future<void> recordScheduledInLedger(ScheduledNotificationLedgerModel entry) async {
    try {
      final box = _ledgerBox;
      if (box == null) return;
      await box.put(entry.notificationId, entry);
    } catch (e) {
      debugPrint('Error recording ledger entry: $e');
    }
  }

  @override
  Future<void> recordScheduledBatchInLedger(List<ScheduledNotificationLedgerModel> entries) async {
    try {
      final box = _ledgerBox;
      if (box == null) return;
      final map = {for (final e in entries) e.notificationId: e};
      await box.putAll(map);
    } catch (e) {
      debugPrint('Error batch recording ledger entries: $e');
    }
  }

  @override
  Future<void> removeLedgerEntry(int notificationId) async {
    try {
      final box = _ledgerBox;
      if (box == null) return;
      await box.delete(notificationId);
    } catch (e) {
      debugPrint('Error removing ledger entry $notificationId: $e');
    }
  }

  @override
  Future<void> removeLedgerEntries(Iterable<int> notificationIds) async {
    try {
      final box = _ledgerBox;
      if (box == null) return;
      await box.deleteAll(notificationIds);
    } catch (e) {
      debugPrint('Error removing multiple ledger entries: $e');
    }
  }

  @override
  Future<void> clearLedger() async {
    try {
      final box = _ledgerBox;
      if (box == null) return;
      await box.clear();
    } catch (e) {
      debugPrint('Error clearing ledger: $e');
    }
  }

  @override
  Future<List<ScheduledNotificationLedgerModel>> getPendingLedgerEntries() async {
    try {
      final box = _ledgerBox;
      if (box == null) return [];
      return box.values.toList();
    } catch (e) {
      debugPrint('Error getting pending ledger entries: $e');
      return [];
    }
  }

  @override
  Future<List<NotificationModel>> materializeFiredLedgerEntries(DateTime now) async {
    try {
      final ledger = _ledgerBox;
      final inbox = _box;
      if (ledger == null || inbox == null) return [];

      final firedEntries = ledger.values
          .where((entry) => entry.fireAt.isBefore(now) || entry.fireAt.isAtSameMomentAs(now))
          .toList();

      if (firedEntries.isEmpty) return [];

      final materialized = <NotificationModel>[];
      final ledgerKeysToRemove = <int>[];

      for (final entry in firedEntries) {
        final dedupeId = '${entry.notificationId}_${entry.fireAt.millisecondsSinceEpoch}';

        if (inbox.get(dedupeId) == null) {
          final model = NotificationModel(
            id: dedupeId,
            title: entry.title,
            body: entry.body,
            categoryIndex: entry.categoryIndex,
            subtypeIndex: entry.subtypeIndex,
            createdAt: entry.fireAt,
            scheduledFor: entry.fireAt,
            isRead: false,
            route: entry.route,
            payloadJson: entry.payloadJson,
          );
          materialized.add(model);
        }
        ledgerKeysToRemove.add(entry.notificationId);
      }

      if (materialized.isNotEmpty) {
        final entriesMap = {for (final m in materialized) m.id: m};
        await inbox.putAll(entriesMap);
        await _pruneOldEntries();
      }

      if (ledgerKeysToRemove.isNotEmpty) {
        await ledger.deleteAll(ledgerKeysToRemove);
      }

      return materialized;
    } catch (e) {
      debugPrint('Error materializing fired ledger entries: $e');
      return [];
    }
  }

  Future<void> _pruneOldEntries() async {
    try {
      final box = _box;
      if (box == null) return;
      if (box.length > maxRetentionCount) {
        final all = box.values.toList();
        all.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        final toDelete = all.sublist(maxRetentionCount);
        for (final item in toDelete) {
          await box.delete(item.id);
        }
      }
    } catch (e) {
      debugPrint('Error pruning notification history: $e');
    }
  }
}
