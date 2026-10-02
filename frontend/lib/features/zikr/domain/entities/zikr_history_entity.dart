class ZikrHistoryEntity {
  final String id;
  final String zikrId;
  final int count;
  final DateTime timestamp;
  final String date;

  const ZikrHistoryEntity({
    required this.id,
    required this.zikrId,
    required this.count,
    required this.timestamp,
    required this.date,
  });

  ZikrHistoryEntity copyWith({
    String? id,
    String? zikrId,
    int? count,
    DateTime? timestamp,
    String? date,
  }) {
    return ZikrHistoryEntity(
      id: id ?? this.id,
      zikrId: zikrId ?? this.zikrId,
      count: count ?? this.count,
      timestamp: timestamp ?? this.timestamp,
      date: date ?? this.date,
    );
  }
}
