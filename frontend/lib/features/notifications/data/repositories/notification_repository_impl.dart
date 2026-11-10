import '../datasources/notification_local_datasource.dart';
import '../models/notification_model.dart';
import '../models/scheduled_notification_ledger_model.dart';
import '../../domain/entities/notification_entity.dart';
import '../../domain/enums/notification_category.dart';
import '../../domain/repositories/notification_repository.dart';

class NotificationRepositoryImpl implements NotificationRepository {
  final NotificationLocalDataSource _localDataSource;

  NotificationRepositoryImpl(this._localDataSource);

  @override
  Future<List<NotificationEntity>> getNotifications() async {
    final models = await _localDataSource.getNotifications();
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Stream<List<NotificationEntity>> watchNotifications() {
    return _localDataSource.watchNotifications().map(
          (models) => models.map((m) => m.toEntity()).toList(),
        );
  }

  @override
  Future<void> saveNotification(NotificationEntity entity) async {
    await _localDataSource
        .saveNotification(NotificationModel.fromEntity(entity));
  }

  @override
  Future<void> saveNotifications(List<NotificationEntity> entities) async {
    final models = entities.map((e) => NotificationModel.fromEntity(e)).toList();
    await _localDataSource.saveNotifications(models);
  }

  @override
  Future<void> markAsRead(String id) async {
    await _localDataSource.markAsRead(id);
  }

  @override
  Future<void> markAllAsRead() async {
    await _localDataSource.markAllAsRead();
  }

  @override
  Future<void> deleteNotification(String id) async {
    await _localDataSource.deleteNotification(id);
  }

  @override
  Future<void> clearAll() async {
    await _localDataSource.clearAll();
  }

  @override
  Future<int> getUnreadCount() async {
    return await _localDataSource.getUnreadCount();
  }

  @override
  Future<List<NotificationEntity>> searchNotifications(
    String query, {
    NotificationCategory? category,
  }) async {
    final all = await getNotifications();
    final lower = query.trim().toLowerCase();

    return all.where((item) {
      if (category != null && item.category != category) {
        return false;
      }
      if (lower.isEmpty) return true;
      return item.title.toLowerCase().contains(lower) ||
          item.body.toLowerCase().contains(lower);
    }).toList();
  }

  @override
  Future<void> recordScheduledInLedger(ScheduledNotificationLedgerModel entry) async {
    await _localDataSource.recordScheduledInLedger(entry);
  }

  @override
  Future<void> recordScheduledBatchInLedger(List<ScheduledNotificationLedgerModel> entries) async {
    await _localDataSource.recordScheduledBatchInLedger(entries);
  }

  @override
  Future<void> removeLedgerEntry(int notificationId) async {
    await _localDataSource.removeLedgerEntry(notificationId);
  }

  @override
  Future<void> removeLedgerEntries(Iterable<int> notificationIds) async {
    await _localDataSource.removeLedgerEntries(notificationIds);
  }

  @override
  Future<void> clearLedger() async {
    await _localDataSource.clearLedger();
  }

  @override
  Future<List<ScheduledNotificationLedgerModel>> getPendingLedgerEntries() async {
    return await _localDataSource.getPendingLedgerEntries();
  }

  @override
  Future<List<NotificationEntity>> materializeFiredLedgerEntries(DateTime now) async {
    final models = await _localDataSource.materializeFiredLedgerEntries(now);
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<void> migrateAndCleanSeededNotifications() async {
    await _localDataSource.migrateAndCleanSeededNotifications();
  }
}
