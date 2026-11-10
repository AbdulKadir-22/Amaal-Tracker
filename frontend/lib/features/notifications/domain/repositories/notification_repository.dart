import '../../domain/entities/notification_entity.dart';
import '../../domain/enums/notification_category.dart';
import '../../data/models/scheduled_notification_ledger_model.dart';

abstract class NotificationRepository {
  Future<List<NotificationEntity>> getNotifications();
  Stream<List<NotificationEntity>> watchNotifications();
  Future<void> saveNotification(NotificationEntity entity);
  Future<void> saveNotifications(List<NotificationEntity> entities);
  Future<void> markAsRead(String id);
  Future<void> markAllAsRead();
  Future<void> deleteNotification(String id);
  Future<void> clearAll();
  Future<int> getUnreadCount();
  Future<List<NotificationEntity>> searchNotifications(
    String query, {
    NotificationCategory? category,
  });

  // Ledger operations
  Future<void> recordScheduledInLedger(ScheduledNotificationLedgerModel entry);
  Future<void> recordScheduledBatchInLedger(List<ScheduledNotificationLedgerModel> entries);
  Future<void> removeLedgerEntry(int notificationId);
  Future<void> removeLedgerEntries(Iterable<int> notificationIds);
  Future<void> clearLedger();
  Future<List<ScheduledNotificationLedgerModel>> getPendingLedgerEntries();
  Future<List<NotificationEntity>> materializeFiredLedgerEntries(DateTime now);

  // Migration
  Future<void> migrateAndCleanSeededNotifications();
}
