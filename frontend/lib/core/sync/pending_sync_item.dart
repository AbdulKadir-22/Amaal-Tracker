class PendingSyncItem {
  final String id;
  final String actionType;
  final String endpoint;
  final String method;
  final Map<String, dynamic> payload;
  final DateTime createdAt;

  PendingSyncItem({
    required this.id,
    required this.actionType,
    required this.endpoint,
    required this.method,
    required this.payload,
    required this.createdAt,
  });

  factory PendingSyncItem.fromJson(Map<String, dynamic> json) {
    return PendingSyncItem(
      id: json['id'] as String? ?? '',
      actionType: json['action_type'] as String? ?? json['actionType'] as String? ?? '',
      endpoint: json['endpoint'] as String? ?? '',
      method: json['method'] as String? ?? 'POST',
      payload: Map<String, dynamic>.from(json['payload'] as Map? ?? {}),
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'action_type': actionType,
      'endpoint': endpoint,
      'method': method,
      'payload': payload,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
