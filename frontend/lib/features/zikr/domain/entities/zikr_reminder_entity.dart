class ZikrReminderEntity {
  final String id;
  final String zikrId;
  final String title;
  final String? description;
  final String time;
  final List<String> repeatDays;
  final String? label;
  final bool enabled;
  final String? iconName;

  const ZikrReminderEntity({
    required this.id,
    required this.zikrId,
    required this.title,
    this.description,
    required this.time,
    required this.repeatDays,
    this.label,
    this.enabled = true,
    this.iconName,
  });

  String get repeatLabel {
    if (label != null && label!.isNotEmpty) return label!;
    if (repeatDays.length == 7) return 'Daily';
    if (repeatDays.length == 5 &&
        !repeatDays.contains('Sat') &&
        !repeatDays.contains('Sun')) {
      return 'Weekdays';
    }
    return repeatDays.join(', ');
  }

  ZikrReminderEntity copyWith({
    String? id,
    String? zikrId,
    String? title,
    String? description,
    String? time,
    List<String>? repeatDays,
    String? label,
    bool? enabled,
    String? iconName,
  }) {
    return ZikrReminderEntity(
      id: id ?? this.id,
      zikrId: zikrId ?? this.zikrId,
      title: title ?? this.title,
      description: description ?? this.description,
      time: time ?? this.time,
      repeatDays: repeatDays ?? this.repeatDays,
      label: label ?? this.label,
      enabled: enabled ?? this.enabled,
      iconName: iconName ?? this.iconName,
    );
  }
}
