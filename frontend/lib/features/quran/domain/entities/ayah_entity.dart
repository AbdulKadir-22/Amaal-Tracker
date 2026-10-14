class AyahEntity {
  final int id;
  final int surahId;
  final int ayahNumber;
  final String textArabic;
  final String textClean;
  final String? translation;
  final String? transliteration;
  final int juz;
  final int hizb;
  final int page;
  final bool sajdah;

  const AyahEntity({
    required this.id,
    required this.surahId,
    required this.ayahNumber,
    required this.textArabic,
    required this.textClean,
    this.translation,
    this.transliteration,
    required this.juz,
    required this.hizb,
    required this.page,
    required this.sajdah,
  });
}
