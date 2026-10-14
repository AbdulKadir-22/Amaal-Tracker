import '../../domain/entities/juz_entity.dart';

class JuzModel extends JuzEntity {
  const JuzModel({
    required super.id,
    required super.startSurahId,
    required super.startAyahNumber,
    required super.endSurahId,
    required super.endAyahNumber,
    required super.startPage,
  });

  factory JuzModel.fromMap(Map<String, Object?> map) {
    return JuzModel(
      id: map['id'] as int,
      startSurahId: map['start_surah_id'] as int,
      startAyahNumber: map['start_ayah_number'] as int,
      endSurahId: map['end_surah_id'] as int,
      endAyahNumber: map['end_ayah_number'] as int,
      startPage: map['start_page'] as int,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'start_surah_id': startSurahId,
      'start_ayah_number': startAyahNumber,
      'end_surah_id': endSurahId,
      'end_ayah_number': endAyahNumber,
      'start_page': startPage,
    };
  }

  JuzEntity toEntity() => this;
}
