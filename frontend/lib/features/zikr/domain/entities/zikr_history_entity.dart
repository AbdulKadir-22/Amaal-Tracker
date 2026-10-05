class ZikrHistoryEntity {
  final String id;
  final String zikrId;
  final String title;
  final String? arabic;
  final int count;
  final int targetCount;
  final DateTime timestamp;
  final String date;

  const ZikrHistoryEntity({
    required this.id,
    required this.zikrId,
    required this.title,
    this.arabic,
    required this.count,
    required this.targetCount,
    required this.timestamp,
    required this.date,
  });

  String get formattedTime {
    final hour = timestamp.hour == 0
        ? 12
        : (timestamp.hour > 12 ? timestamp.hour - 12 : timestamp.hour);
    final minute = timestamp.minute.toString().padLeft(2, '0');
    final period = timestamp.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $period';
  }

  ZikrHistoryEntity copyWith({
    String? id,
    String? zikrId,
    String? title,
    String? arabic,
    int? count,
    int? targetCount,
    DateTime? timestamp,
    String? date,
  }) {
    return ZikrHistoryEntity(
      id: id ?? this.id,
      zikrId: zikrId ?? this.zikrId,
      title: title ?? this.title,
      arabic: arabic ?? this.arabic,
      count: count ?? this.count,
      targetCount: targetCount ?? this.targetCount,
      timestamp: timestamp ?? this.timestamp,
      date: date ?? this.date,
    );
  }
}
