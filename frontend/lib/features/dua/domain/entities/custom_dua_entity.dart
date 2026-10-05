import 'dua_entity.dart';

enum SaveTarget {
  myDuas,
  bookmarks,
}

class CustomDuaEntity {
  final int id;
  final String title;
  final String? arabicText;
  final String? transliteration;
  final String? translation;
  final String? reference;
  final int categoryId;
  final List<String> tags;
  final String? reminderTime;
  final SaveTarget saveTarget;
  final int? targetCount;
  final DateTime createdAt;

  const CustomDuaEntity({
    this.id = 0,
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
}

