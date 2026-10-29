class NaflLogEntity {
  final String id;
  final String prayerId;
  final String dateKey; // yyyy-MM-dd
  final int rakat;
  final String? note;
  final DateTime createdAt;

  const NaflLogEntity({
    required this.id,
    required this.prayerId,
    required this.dateKey,
    required this.rakat,
    this.note,
    required this.createdAt,
  });

  NaflLogEntity copyWith({
    String? id,
    String? prayerId,
    String? dateKey,
    int? rakat,
    String? note,
    DateTime? createdAt,
  }) {
    return NaflLogEntity(
      id: id ?? this.id,
      prayerId: prayerId ?? this.prayerId,
      dateKey: dateKey ?? this.dateKey,
      rakat: rakat ?? this.rakat,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
