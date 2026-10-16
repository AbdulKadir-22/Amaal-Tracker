import '../../data/reports_completion_policy.dart';
import '../models/daily_completion_stats.dart';
import '../models/overall_streak_result.dart';

/// Pure domain use case calculating current and longest overall streaks.
///
/// **Rules**:
/// 1. A day qualifies toward streak when its [completionPercent] (with skipped items excluded)
///    is >= [qualifyingThreshold] (default 100.0%).
/// 2. If [today] is not yet complete (in-progress), it does not break the streak.
///    The current streak counts unbroken qualifying days ending yesterday.
/// 3. If [today] meets the qualifying threshold, it is counted in the current streak.
/// 4. Transparent days: days with 0 counted items (e.g. all scheduled prayers or habits skipped
///    due to menstrual/period mode) neither break nor increment the streak count.
/// 5. Past days with uncompleted counted items or missing activity break the streak.
class CalculateOverallStreakUseCase {
  const CalculateOverallStreakUseCase();

  OverallStreakResult call({
    required List<DailyCompletionStats> stats,
    DateTime? referenceDate,
    double? qualifyingThreshold,
  }) {
    if (stats.isEmpty) {
      return const OverallStreakResult();
    }

    final threshold =
        qualifyingThreshold ?? ReportsCompletionPolicy.qualifyingDayThresholdPercent;
    final now = referenceDate ?? DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    // Index stats by normalized midnight date
    final statsByDate = <DateTime, DailyCompletionStats>{};
    for (final s in stats) {
      final d = DateTime(s.date.year, s.date.month, s.date.day);
      statsByDate[d] = s;
    }

    bool isQualifying(DateTime d) {
      final s = statsByDate[d];
      if (s == null) return false;
      return s.countedTotal > 0 && s.completionPercent >= threshold;
    }

    bool isTransparent(DateTime d) {
      final s = statsByDate[d];
      if (s == null) return false;
      // Day where items were tracked but all were skipped (e.g. period mode)
      return s.total > 0 && s.countedTotal <= 0;
    }

    // ── 1. Current Streak Walk ──
    int currentStreak = 0;
    DateTime checkDay;

    if (isQualifying(today)) {
      currentStreak++;
      checkDay = today.subtract(const Duration(days: 1));
    } else {
      // Today in progress: does not break streak, check backward from yesterday
      checkDay = today.subtract(const Duration(days: 1));
    }

    while (true) {
      if (isTransparent(checkDay)) {
        // Transparent day: skip without breaking or incrementing
        checkDay = checkDay.subtract(const Duration(days: 1));
        continue;
      }

      if (isQualifying(checkDay)) {
        currentStreak++;
        checkDay = checkDay.subtract(const Duration(days: 1));
      } else {
        break;
      }
    }

    // ── 2. Longest Streak Walk ──
    // Determine the earliest recorded date
    final validDates = statsByDate.keys.where((d) => !d.isAfter(today)).toList();
    if (validDates.isEmpty) {
      return OverallStreakResult(
        currentStreak: currentStreak,
        longestStreak: currentStreak,
      );
    }
    validDates.sort();

    final earliestDate = validDates.first;
    int longestStreak = 0;
    int runningStreak = 0;
    DateTime cursor = earliestDate;

    while (!cursor.isAfter(today)) {
      if (isTransparent(cursor)) {
        // Transparent day: preserves running streak without incrementing
        cursor = cursor.add(const Duration(days: 1));
        continue;
      }

      if (isQualifying(cursor)) {
        runningStreak++;
        if (runningStreak > longestStreak) {
          longestStreak = runningStreak;
        }
      } else {
        // If today is not qualifying, today is in-progress and does NOT reset the past running streak
        if (cursor != today) {
          runningStreak = 0;
        }
      }

      cursor = cursor.add(const Duration(days: 1));
    }

    if (currentStreak > longestStreak) {
      longestStreak = currentStreak;
    }

    return OverallStreakResult(
      currentStreak: currentStreak,
      longestStreak: longestStreak,
    );
  }
}
