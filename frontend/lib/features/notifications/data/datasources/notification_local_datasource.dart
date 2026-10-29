import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import '../../../../constants/storage/storage_keys.dart';
import '../models/notification_model.dart';

abstract class NotificationLocalDataSource {
  Future<List<NotificationModel>> getNotifications();
  Future<void> saveNotification(NotificationModel model);
  Future<void> saveNotifications(List<NotificationModel> models);
  Future<void> markAsRead(String id);
  Future<void> markAllAsRead();
  Future<void> deleteNotification(String id);
  Future<void> clearAll();
  Future<int> getUnreadCount();
}

class NotificationLocalDataSourceImpl implements NotificationLocalDataSource {
  static const int maxRetentionCount = 200;

  Box<NotificationModel>? get _box {
    if (!Hive.isBoxOpen(StorageKeys.notificationsBox)) return null;
    return Hive.box<NotificationModel>(StorageKeys.notificationsBox);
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
