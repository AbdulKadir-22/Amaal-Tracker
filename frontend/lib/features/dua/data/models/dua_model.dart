import '../../domain/entities/dua_entity.dart';

class DuaModel extends DuaEntity {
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
  });

  factory DuaModel.fromMap(Map<String, dynamic> map) {
    return DuaModel(
      id: map['id'] as int,
      categoryId: map['category_id'] as int,
      title: map['title'] as String,
      arabicText: map['arabic_text'] as String,
      transliteration: map['transliteration'] as String?,
      translation: map['translation'] as String,
      reference: map['reference'] as String?,
      arabicAudioUrl: map['arabic_audio_url'] as String?,
      translationAudioUrl: map['translation_audio_url'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'category_id': categoryId,
      'title': title,
      'arabic_text': arabicText,
      'transliteration': transliteration,
      'translation': translation,
      'reference': reference,
      'arabic_audio_url': arabicAudioUrl,
      'translation_audio_url': translationAudioUrl,
    };
  }
}
