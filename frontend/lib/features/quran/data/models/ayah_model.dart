import '../../domain/entities/ayah_entity.dart';

class AyahModel extends AyahEntity {
  const AyahModel({
    required super.id,
    required super.surahId,
    required super.ayahNumber,
    required super.textArabic,
    required super.textClean,
    super.translation,
    super.transliteration,
    required super.juz,
    required super.hizb,
    required super.page,
    required super.sajdah,
  });

  factory AyahModel.fromMap(Map<String, Object?> map) {
    return AyahModel(
      id: map['id'] as int,
      surahId: map['surah_id'] as int,
      ayahNumber: map['ayah_number'] as int,
      textArabic: map['text_arabic'] as String,
      textClean: map['text_clean'] as String,
      translation: map['translation'] as String?,
      transliteration: map['transliteration'] as String?,
      juz: map['juz'] as int,
      hizb: map['hizb'] as int,
      page: map['page'] as int,
      sajdah: (map['sajdah'] as int? ?? 0) == 1,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'surah_id': surahId,
      'ayah_number': ayahNumber,
      'text_arabic': textArabic,
      'text_clean': textClean,
      'translation': translation,
      'transliteration': transliteration,
      'juz': juz,
      'hizb': hizb,
      'page': page,
      'sajdah': sajdah ? 1 : 0,
    };
  }

  AyahEntity toEntity() => this;
}
