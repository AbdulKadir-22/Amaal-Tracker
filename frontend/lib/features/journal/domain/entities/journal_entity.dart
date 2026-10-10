class JournalEntity {
  final String id;
  final DateTime date;
  final String title;
  final String content;
  final List<String> keyReflections;
  final DateTime createdAt;
  final DateTime updatedAt;

  const JournalEntity({
    required this.id,
    required this.date,
    required this.title,
    required this.content,
    required this.keyReflections,
    required this.createdAt,
    required this.updatedAt,
  });

  JournalEntity copyWith({
    String? id,
    DateTime? date,
    String? title,
    String? content,
    List<String>? keyReflections,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return JournalEntity(
      id: id ?? this.id,
      date: date ?? this.date,
      title: title ?? this.title,
      content: content ?? this.content,
      keyReflections: keyReflections ?? this.keyReflections,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
  
    return other is JournalEntity &&
      other.id == id &&
      other.date == date &&
      other.title == title &&
      other.content == content &&
      _listEquals(other.keyReflections, keyReflections) &&
      other.createdAt == createdAt &&
      other.updatedAt == updatedAt;
  }

  @override
  int get hashCode {
    return id.hashCode ^
      date.hashCode ^
      title.hashCode ^
      content.hashCode ^
      keyReflections.hashCode ^
      createdAt.hashCode ^
      updatedAt.hashCode;
  }

  bool _listEquals(List<String> a, List<String> b) {
    if (identical(a, b)) return true;
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
