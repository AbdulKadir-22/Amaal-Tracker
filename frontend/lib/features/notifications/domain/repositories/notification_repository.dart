import '../../domain/entities/notification_entity.dart';
import '../../domain/enums/notification_category.dart';

abstract class NotificationRepository {
  Future<List<NotificationEntity>> getNotifications();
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
}
