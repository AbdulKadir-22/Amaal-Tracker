import '../enums/notification_category.dart';
import '../enums/notification_subtype.dart';

class NotificationEntity {
  final String id;
  final String title;
  final String body;
  final NotificationCategory category;
  final NotificationSubtype subtype;
  final DateTime createdAt;
  final DateTime? scheduledFor;
  final bool isRead;
  final String route;
  final String? payload;

  const NotificationEntity({
    required this.id,
    required this.title,
    required this.body,
    required this.category,
    required this.subtype,
    required this.createdAt,
    this.scheduledFor,
    this.isRead = false,
    required this.route,
    this.payload,
  });

  NotificationEntity copyWith({
    String? id,
    String? title,
    String? body,
    NotificationCategory? category,
    NotificationSubtype? subtype,
    DateTime? createdAt,
    DateTime? scheduledFor,
    bool? isRead,
    String? route,
    String? payload,
  }) {
    return NotificationEntity(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      category: category ?? this.category,
      subtype: subtype ?? this.subtype,
      createdAt: createdAt ?? this.createdAt,
      scheduledFor: scheduledFor ?? this.scheduledFor,
      isRead: isRead ?? this.isRead,
      route: route ?? this.route,
      payload: payload ?? this.payload,
    );
  }
}
