import '../../domain/entities/dua_entity.dart';

class DuaModel extends DuaEntity {
  final int sortOrder;

  const DuaModel({
    required super.id,
    required super.categoryId,
    required super.title,
    required super.arabicText,
    super.transliteration,
    required super.translation,
    super.reference,
    super.arabicAudioUrl,
    super.translationAudioUrl,
    this.sortOrder = 0,
    super.isCustom = false,
  });

  factory DuaModel.fromJson(Map<String, dynamic> json) {
    return DuaModel(
      id: json['id']?.toString() ?? '',
      categoryId: json['categoryId']?.toString() ?? '',
      title: json['title'] as String? ?? '',
      arabicText: (json['arabic'] ?? json['arabic_text'] ?? '') as String,
      transliteration: json['transliteration'] as String?,
      translation: json['translation'] as String? ?? '',
      reference: json['reference'] as String?,
      arabicAudioUrl: json['arabicAudioUrl'] as String?,
      translationAudioUrl: json['translationAudioUrl'] as String?,
      sortOrder: json['sortOrder'] as int? ?? 0,
      isCustom: json['isCustom'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'categoryId': categoryId,
      'title': title,
      'arabic': arabicText,
      'transliteration': transliteration,
      'translation': translation,
      'reference': reference,
      'arabicAudioUrl': arabicAudioUrl,
      'translationAudioUrl': translationAudioUrl,
      'sortOrder': sortOrder,
      'isCustom': isCustom,
    };
  }
}
