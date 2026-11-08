import '../../domain/entities/custom_dua_entity.dart';

class CustomDuaModel extends CustomDuaEntity {
  const CustomDuaModel({
    required super.id,
    required super.title,
    super.arabicText,
    super.transliteration,
    super.translation,
    super.reference,
    required super.categoryId,
    super.tags = const [],
    super.reminderTime,
    super.saveTarget = SaveTarget.myDuas,
    super.targetCount,
    required super.createdAt,
    super.updatedAt,
  });

  factory CustomDuaModel.fromJson(Map<String, dynamic> json) {
    return CustomDuaModel(
      id: json['id']?.toString() ?? '',
      title: json['title'] as String? ?? '',
      arabicText: json['arabicText'] as String?,
      transliteration: json['transliteration'] as String?,
      translation: json['translation'] as String?,
      reference: json['reference'] as String?,
      categoryId: json['categoryId']?.toString() ?? 'cat_1',
      tags: (json['tags'] as List?)?.cast<String>() ?? const [],
      reminderTime: json['reminderTime'] as String?,
      saveTarget: json['saveTarget'] == 'bookmarks' ? SaveTarget.bookmarks : SaveTarget.myDuas,
      targetCount: json['targetCount'] as int?,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'arabicText': arabicText,
      'transliteration': transliteration,
      'translation': translation,
      'reference': reference,
      'categoryId': categoryId,
      'tags': tags,
      'reminderTime': reminderTime,
      'saveTarget': saveTarget == SaveTarget.bookmarks ? 'bookmarks' : 'myDuas',
      'targetCount': targetCount,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }
}
