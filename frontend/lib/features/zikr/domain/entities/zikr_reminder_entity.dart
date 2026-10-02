class ZikrReminderEntity {
  final String id;
  final String zikrId;
  final String time;
  final List<String> repeatDays;
  final String? label;
  final bool enabled;

  const ZikrReminderEntity({
    required this.id,
    required this.zikrId,
    required this.time,
    required this.repeatDays,
    this.label,
    this.enabled = true,
  });

  ZikrReminderEntity copyWith({
    String? id,
    String? zikrId,
    String? time,
    List<String>? repeatDays,
    String? label,
    bool? enabled,
  }) {
    return ZikrReminderEntity(
      id: id ?? this.id,
      zikrId: zikrId ?? this.zikrId,
      time: time ?? this.time,
      repeatDays: repeatDays ?? this.repeatDays,
      label: label ?? this.label,
      enabled: enabled ?? this.enabled,
    );
  }
}
