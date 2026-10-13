import '../entities/reading_session_entity.dart';
import '../models/reading_streak_result.dart';
import '../repositories/quran_repository.dart';

class CalculateReadingStreakUsecase {
  final QuranRepository repository;

  const CalculateReadingStreakUsecase(this.repository);

  Future<ReadingStreakResult> call({
    List<ReadingSessionEntity>? sessions,
    DateTime? referenceDate,
  }) async {
    final sessionList = sessions ?? await repository.getReadingSessions();
    return calculate(sessionList, referenceDate: referenceDate);
  }

  ReadingStreakResult calculate(
    List<ReadingSessionEntity> sessions, {
    DateTime? referenceDate,
  }) {
    if (sessions.isEmpty) {
      return const ReadingStreakResult();
    }

    final now = referenceDate ?? DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    // Collect all unique session dates normalized to midnight
    final sessionDates = <DateTime>{};
    for (final s in sessions) {
      final d = DateTime(s.startedAt.year, s.startedAt.month, s.startedAt.day);
      sessionDates.add(d);
    }

    final hasReadToday = sessionDates.contains(today);

    // Current streak walk backwards from today or yesterday
    int currentStreak = 0;
    DateTime checkDay = hasReadToday ? today : today.subtract(const Duration(days: 1));

    while (sessionDates.contains(checkDay)) {
      currentStreak++;
      checkDay = checkDay.subtract(const Duration(days: 1));
    }

    // Longest streak calculation across all unique days sorted chronologically
    final sortedDates = sessionDates.toList()..sort();
    int longestStreak = 0;
    int runningStreak = 0;
    DateTime? prevDate;

    for (final d in sortedDates) {
      if (prevDate == null) {
        runningStreak = 1;
      } else {
        final diffInDays = d.difference(prevDate).inDays;
        if (diffInDays == 1) {
          runningStreak++;
        } else if (diffInDays > 1) {
          runningStreak = 1;
        }
      }
      if (runningStreak > longestStreak) {
        longestStreak = runningStreak;
      }
      prevDate = d;
    }

    if (currentStreak > longestStreak) {
      longestStreak = currentStreak;
    }

    return ReadingStreakResult(
      currentStreak: currentStreak,
      longestStreak: longestStreak,
      hasReadToday: hasReadToday,
    );
  }
}
