import 'dart:convert';

/// Typed payload attached to all scheduled notifications.
class NotificationPayload {
  final String type; // 'salah', 'zikr', 'report', 'system'
  final String route;
  final String? entityId;
  final String? historyId;

  const NotificationPayload({
    required this.type,
    required this.route,
    this.entityId,
    this.historyId,
  });

  Map<String, dynamic> toMap() => {
        'type': type,
        'route': route,
        if (entityId != null) 'entityId': entityId,
        if (historyId != null) 'historyId': historyId,
      };

  String toJson() => jsonEncode(toMap());

  factory NotificationPayload.fromMap(Map<String, dynamic> map) {
    return NotificationPayload(
      type: map['type'] as String? ?? 'system',
      route: map['route'] as String? ?? '/notifications',
      entityId: map['entityId'] as String?,
      historyId: map['historyId'] as String?,
    );
  }

  factory NotificationPayload.fromJson(String? jsonString) {
    if (jsonString == null || jsonString.isEmpty) {
      return const NotificationPayload(type: 'system', route: '/notifications');
    }
    try {
      final decoded = jsonDecode(jsonString);
      if (decoded is Map<String, dynamic>) {
        return NotificationPayload.fromMap(decoded);
      } else if (decoded is Map) {
        return NotificationPayload.fromMap(Map<String, dynamic>.from(decoded));
      }
    } catch (_) {
      // Fallback gracefully on malformed payload
    }
    return const NotificationPayload(type: 'system', route: '/notifications');
  }
}
