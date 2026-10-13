import '../../domain/entities/surah_entity.dart';

class SurahModel extends SurahEntity {
  const SurahModel({
    required super.id,
    required super.nameArabic,
    required super.nameEnglish,
    required super.nameTransliteration,
    required super.revelationType,
    required super.ayahCount,
    super.orderRevealed,
    required super.startPage,
  });

  factory SurahModel.fromMap(Map<String, Object?> map) {
    return SurahModel(
      id: map['id'] as int,
      nameArabic: map['name_arabic'] as String,
      nameEnglish: map['name_english'] as String,
      nameTransliteration: map['name_transliteration'] as String,
      revelationType: map['revelation_type'] as String,
      ayahCount: map['ayah_count'] as int,
      orderRevealed: map['order_revealed'] as int?,
      startPage: map['start_page'] as int,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'name_arabic': nameArabic,
      'name_english': nameEnglish,
      'name_transliteration': nameTransliteration,
      'revelation_type': revelationType,
      'ayah_count': ayahCount,
      'order_revealed': orderRevealed,
      'start_page': startPage,
    };
  }

  SurahEntity toEntity() => this;
}
