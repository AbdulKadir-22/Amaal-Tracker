import 'dua_entity.dart';

enum SaveTarget {
  myDuas,
  bookmarks,
}

class CustomDuaEntity {
  final String id;
  final String title;
  final String? arabicText;
  final String? transliteration;
  final String? translation;
  final String? reference;
  final String categoryId;
  final List<String> tags;
  final String? reminderTime;
  final SaveTarget saveTarget;
  final int? targetCount;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const CustomDuaEntity({
    required this.id,
    required this.title,
    this.arabicText,
    this.transliteration,
    this.translation,
    this.reference,
    required this.categoryId,
    this.tags = const [],
    this.reminderTime,
    this.saveTarget = SaveTarget.myDuas,
    this.targetCount,
    required this.createdAt,
    this.updatedAt,
  });

  DuaEntity toDuaEntity() {
    return DuaEntity(
      id: id,
      categoryId: categoryId,
      title: title,
      arabicText: arabicText ?? '',
      transliteration: transliteration,
      translation: translation ?? '',
      reference: reference,
      isCustom: true,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CustomDuaEntity && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
