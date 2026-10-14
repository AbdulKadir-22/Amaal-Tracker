import '../entities/reading_session_entity.dart';
import '../entities/surah_entity.dart';
import '../models/quran_completion_result.dart';
import '../repositories/quran_repository.dart';

class CalculateQuranCompletionUsecase {
  final QuranRepository repository;

  const CalculateQuranCompletionUsecase(this.repository);

  Future<QuranCompletionResult> call({
    List<ReadingSessionEntity>? sessions,
    List<SurahEntity>? surahs,
  }) async {
    final sessionList = sessions ?? await repository.getReadingSessions();
    final surahList = surahs ?? await repository.getSurahs();

    return calculate(sessionList: sessionList, surahs: surahList);
  }

  QuranCompletionResult calculate({
    required List<ReadingSessionEntity> sessionList,
    required List<SurahEntity> surahs,
  }) {
    if (surahs.isEmpty) {
      return const QuranCompletionResult();
    }

    // Group intervals by surahId
    final intervalsBySurah = <int, List<({int start, int end})>>{};
    for (final s in sessionList) {
      if (s.ayahsRead <= 0 || s.startAyah <= 0 || s.endAyah < s.startAyah) continue;
      intervalsBySurah.putIfAbsent(s.surahId, () => []).add(
        (start: s.startAyah, end: s.endAyah),
      );
    }

    int totalQuranAyahs = 0;
    int totalUniqueAyahsRead = 0;
    int surahsReadCount = 0;
    final progressList = <SurahProgressItem>[];

    for (final surah in surahs) {
      totalQuranAyahs += surah.ayahCount;
      final rawIntervals = intervalsBySurah[surah.id] ?? const [];
      final merged = mergeIntervals(rawIntervals);

      int readInSurah = 0;
      for (final interval in merged) {
        // Clamp to surah ayahCount to be safe
        final start = interval.start.clamp(1, surah.ayahCount);
        final end = interval.end.clamp(1, surah.ayahCount);
        if (end >= start) {
          readInSurah += (end - start + 1);
        }
      }

      final surahPercent = surah.ayahCount > 0
          ? (readInSurah / surah.ayahCount).clamp(0.0, 1.0)
          : 0.0;

      if (readInSurah > 0) {
        surahsReadCount++;
        totalUniqueAyahsRead += readInSurah;
      }

      progressList.add(
        SurahProgressItem(
          surahId: surah.id,
          surahNameEnglish: surah.nameTransliteration.isNotEmpty ? surah.nameTransliteration : surah.nameEnglish,
          surahNameArabic: surah.nameArabic,
          juz: 1, // Will be enriched or display default
          startPage: surah.startPage,
          endPage: surah.startPage, // estimated or computed
          ayahsRead: readInSurah,
          totalAyahs: surah.ayahCount,
          percentage: surahPercent,
        ),
      );
    }

    final overallPercent = totalQuranAyahs > 0
        ? (totalUniqueAyahsRead / totalQuranAyahs).clamp(0.0, 1.0)
        : 0.0;

    // Estimate completed Juz (roughly 30 juz proportional or based on progress)
    final juzCompleted = (overallPercent * 30).floor().clamp(0, 30);

    return QuranCompletionResult(
      overallPercentage: overallPercent,
      uniqueAyahsRead: totalUniqueAyahsRead,
      totalAyahs: totalQuranAyahs,
      surahsReadCount: surahsReadCount,
      totalSurahs: surahs.length,
      juzCompletedCount: juzCompleted,
      totalJuz: 30,
      surahProgress: progressList,
    );
  }

  static List<({int start, int end})> mergeIntervals(List<({int start, int end})> intervals) {
    if (intervals.isEmpty) return const [];
    final sorted = List.of(intervals)..sort((a, b) => a.start.compareTo(b.start));
    final merged = <({int start, int end})>[sorted.first];

    for (int i = 1; i < sorted.length; i++) {
      final current = sorted[i];
      final last = merged.last;

      if (current.start <= last.end + 1) {
        // Overlapping or adjacent
        merged[merged.length - 1] = (
          start: last.start,
          end: current.end > last.end ? current.end : last.end,
        );
      } else {
        merged.add(current);
      }
    }
    return merged;
  }
}
