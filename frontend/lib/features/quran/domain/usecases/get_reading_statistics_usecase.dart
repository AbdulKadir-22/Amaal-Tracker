import '../entities/reading_session_entity.dart';
import '../models/reading_statistics_result.dart';
import '../repositories/quran_repository.dart';

class GetReadingStatisticsUsecase {
  final QuranRepository repository;

  const GetReadingStatisticsUsecase(this.repository);

  Future<ReadingStatisticsResult> call({
    List<ReadingSessionEntity>? sessions,
    DateTime? referenceDate,
  }) async {
    final sessionList = sessions ?? await repository.getReadingSessions();
    final progress = await repository.getReadingProgress();
    final totalAyahs = progress?.totalAyahsRead ?? 0;

    return calculate(
      sessionList,
      totalAyahsRead: totalAyahs,
      referenceDate: referenceDate,
    );
  }

  ReadingStatisticsResult calculate(
    List<ReadingSessionEntity> sessions, {
    int totalAyahsRead = 0,
    DateTime? referenceDate,
  }) {
    if (sessions.isEmpty) {
      return ReadingStatisticsResult(
        totalAyahsRead: totalAyahsRead,
      );
    }

    final now = referenceDate ?? DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final sevenDaysAgo = today.subtract(const Duration(days: 6)); // 7-day window including today

    int totalSessions = sessions.length;
    int totalDuration = 0;
    int ayahsLast7Days = 0;
    final surahCounts = <int, int>{};

    for (final s in sessions) {
      totalDuration += s.durationSeconds;

      // Count by surah
      surahCounts[s.surahId] = (surahCounts[s.surahId] ?? 0) + s.ayahsRead;

      // Check if within last 7 days
      final sessionDay = DateTime(s.startedAt.year, s.startedAt.month, s.startedAt.day);
      if (!sessionDay.isBefore(sevenDaysAgo) && !sessionDay.isAfter(today)) {
        ayahsLast7Days += s.ayahsRead;
      }
    }

    // Most read surah
    int? mostReadSurahId;
    int maxAyahsInSurah = 0;
    for (final entry in surahCounts.entries) {
      if (entry.value > maxAyahsInSurah) {
        maxAyahsInSurah = entry.value;
        mostReadSurahId = entry.key;
      }
    }

    final double avgPerDay = ayahsLast7Days / 7.0;

    return ReadingStatisticsResult(
      totalAyahsRead: totalAyahsRead > 0
          ? totalAyahsRead
          : sessions.fold<int>(0, (sum, s) => sum + s.ayahsRead),
      totalSessions: totalSessions,
      totalDurationSeconds: totalDuration,
      averageAyahsPerDayLast7Days: avgPerDay,
      mostReadSurahId: mostReadSurahId,
    );
  }
}
