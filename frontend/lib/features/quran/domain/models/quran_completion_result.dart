class SurahProgressItem {
  final int surahId;
  final String surahNameEnglish;
  final String surahNameArabic;
  final int juz;
  final int startPage;
  final int endPage;
  final int ayahsRead;
  final int totalAyahs;
  final double percentage;

  const SurahProgressItem({
    required this.surahId,
    required this.surahNameEnglish,
    required this.surahNameArabic,
    required this.juz,
    required this.startPage,
    required this.endPage,
    required this.ayahsRead,
    required this.totalAyahs,
    required this.percentage,
  });
}

class QuranCompletionResult {
  final double overallPercentage;
  final int uniqueAyahsRead;
  final int totalAyahs;
  final int surahsReadCount;
  final int totalSurahs;
  final int juzCompletedCount;
  final int totalJuz;
  final List<SurahProgressItem> surahProgress;

  const QuranCompletionResult({
    this.overallPercentage = 0.0,
    this.uniqueAyahsRead = 0,
    this.totalAyahs = 6236,
    this.surahsReadCount = 0,
    this.totalSurahs = 114,
    this.juzCompletedCount = 0,
    this.totalJuz = 30,
    this.surahProgress = const [],
  });
}
