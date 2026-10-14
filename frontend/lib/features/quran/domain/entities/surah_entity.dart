class SurahEntity {
  final int id;
  final String nameArabic;
  final String nameEnglish;
  final String nameTransliteration;
  final String revelationType;
  final int ayahCount;
  final int? orderRevealed;
  final int startPage;

  const SurahEntity({
    required this.id,
    required this.nameArabic,
    required this.nameEnglish,
    required this.nameTransliteration,
    required this.revelationType,
    required this.ayahCount,
    this.orderRevealed,
    required this.startPage,
  });
}
