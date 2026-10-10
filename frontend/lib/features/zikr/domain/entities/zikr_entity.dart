class ZikrEntity {
  final String id;
  final String title;
  final String? arabic;
  final String? translation;
  final int targetCount;
  final int currentCount;
  final String? reminderTime;
  final List<String> repeatDays;
  final String? reminderLabel;
  final DateTime createdAt;
  final bool isCustom;

  const ZikrEntity({
    required this.id,
    required this.title,
    this.arabic,
    this.translation,
    required this.targetCount,
    this.currentCount = 0,
    this.reminderTime,
    this.repeatDays = const [],
    this.reminderLabel,
    required this.createdAt,
    this.isCustom = true,
  });

  double get progressRatio {
    if (targetCount <= 0) return 0.0;
    return (currentCount / targetCount).clamp(0.0, 1.0);
  }

  String get progressText => targetCount > 0 ? '$currentCount / $targetCount' : '$currentCount';
  int get remaining => targetCount > 0 ? (targetCount - currentCount).clamp(0, targetCount) : 0;

  ZikrEntity copyWith({
    String? id,
    String? title,
    String? arabic,
    String? translation,
    int? targetCount,
    int? currentCount,
    String? reminderTime,
    List<String>? repeatDays,
    String? reminderLabel,
    DateTime? createdAt,
    bool? isCustom,
  }) {
    return ZikrEntity(
      id: id ?? this.id,
      title: title ?? this.title,
      arabic: arabic ?? this.arabic,
      translation: translation ?? this.translation,
      targetCount: targetCount ?? this.targetCount,
      currentCount: currentCount ?? this.currentCount,
      reminderTime: reminderTime ?? this.reminderTime,
      repeatDays: repeatDays ?? this.repeatDays,
      reminderLabel: reminderLabel ?? this.reminderLabel,
      createdAt: createdAt ?? this.createdAt,
      isCustom: isCustom ?? this.isCustom,
    );
  }
}
