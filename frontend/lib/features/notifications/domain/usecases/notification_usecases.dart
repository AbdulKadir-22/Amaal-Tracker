import '../../domain/entities/notification_entity.dart';
import '../../domain/repositories/notification_repository.dart';

class GetNotificationsUseCase {
  final NotificationRepository _repository;
  const GetNotificationsUseCase(this._repository);

  Future<List<NotificationEntity>> call() => _repository.getNotifications();
}

class MarkAsReadUseCase {
  final NotificationRepository _repository;
  const MarkAsReadUseCase(this._repository);

  Future<void> call(String id) => _repository.markAsRead(id);
}

class MarkAllAsReadUseCase {
  final NotificationRepository _repository;
  const MarkAllAsReadUseCase(this._repository);

  Future<void> call() => _repository.markAllAsRead();
}

class DeleteNotificationUseCase {
  final NotificationRepository _repository;
  const DeleteNotificationUseCase(this._repository);

  Future<void> call(String id) => _repository.deleteNotification(id);
}

class ClearAllNotificationsUseCase {
  final NotificationRepository _repository;
  const ClearAllNotificationsUseCase(this._repository);

  Future<void> call() => _repository.clearAll();
}

class GetUnreadCountUseCase {
  final NotificationRepository _repository;
  const GetUnreadCountUseCase(this._repository);

  Future<int> call() => _repository.getUnreadCount();
}

class LogNotificationUseCase {
  final NotificationRepository _repository;
  const LogNotificationUseCase(this._repository);

  Future<void> call(NotificationEntity entity) =>
      _repository.saveNotification(entity);
}
