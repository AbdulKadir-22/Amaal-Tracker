import '../../data/models/daily_prayer_log.dart';
import '../../data/models/prayer_entry.dart';
import '../../data/models/prayer_status.dart';
import '../models/streak_result.dart';

/// Pure use case for recomputing current and longest Salah streaks.
///
/// Rules:
/// 1. Day boundary is midnight (12:00 AM). Dates are normalized to DateTime(y, m, d).
/// 2. A day counts toward streak if ALL 5 prayers for that day are in
///    {PrayerStatus.completed, PrayerStatus.qadha, PrayerStatus.exempted}.
/// 3. Period-mode (exempted) days neither break nor increment the visible streak
///    count — they are transparent/skipped during the walk.
/// 4. A day with 1+ [PrayerStatus.missed] prayers breaks the streak at that point.
/// 5. Retroactive updates (e.g. marking missed -> qadha) immediately restore streak.
class CalculateStreakUseCase {
  const CalculateStreakUseCase();

  StreakResult call(
    List<DailyPrayerLog> logs,
    Map<String, PrayerEntry> entriesMap, {
    DateTime? today,
  }) {
    if (logs.isEmpty) {
      return const StreakResult(currentStreak: 0, longestStreak: 0);
    }

    final normalizedToday = _normalizeDate(today ?? DateTime.now());

    // Map logs by date string (yyyy-MM-dd)
    final logMap = <String, DailyPrayerLog>{};
    for (final log in logs) {
      logMap[_dateKey(log.date)] = log;
    }

    // Sort all unique dates chronologically
    final sortedDates = logMap.keys.toList()
      ..sort((a, b) => a.compareTo(b));

    int longestStreak = 0;
    int tempStreak = 0;

    for (final dateKey in sortedDates) {
      final log = logMap[dateKey]!;
      final dayState = _evaluateDay(log, entriesMap);

      if (dayState == _DayEvaluationState.completed) {
        tempStreak++;
        if (tempStreak > longestStreak) {
          longestStreak = tempStreak;
        }
      } else if (dayState == _DayEvaluationState.exempted) {
        // Exempted days do not break the streak sequence
        continue;
      } else if (dayState == _DayEvaluationState.failed) {
        tempStreak = 0;
      } else {
        // Incomplete / in-progress past day breaks contiguous streak scanning
        tempStreak = 0;
      }
    }

    // ── Current Streak Walk ──
    int currentStreak = 0;
    DateTime cursor = normalizedToday;

    // Check if we have logs on or before cursor
    final earliestLogDate = _normalizeDate(logMap[sortedDates.first]!.date);

    while (!cursor.isBefore(earliestLogDate)) {
      final key = _dateKey(cursor);
      final log = logMap[key];

      if (log == null) {
        // If cursor is today and no log exists yet, today is in-progress (0 streak added, move to yesterday)
        if (cursor == normalizedToday) {
          cursor = cursor.subtract(const Duration(days: 1));
          continue;
        } else {
          // Past missing log breaks streak
          break;
        }
      }

      final dayState = _evaluateDay(log, entriesMap);

      if (dayState == _DayEvaluationState.completed) {
        currentStreak++;
        cursor = cursor.subtract(const Duration(days: 1));
      } else if (dayState == _DayEvaluationState.exempted) {
        // Transparent skip (neither breaks nor increments)
        cursor = cursor.subtract(const Duration(days: 1));
      } else if (dayState == _DayEvaluationState.inProgress) {
        if (cursor == normalizedToday) {
          // Today in-progress does not break streak, step to yesterday
          cursor = cursor.subtract(const Duration(days: 1));
        } else {
          // Past in-progress day breaks current streak
          break;
        }
      } else {
        // _DayEvaluationState.failed (has missed prayer)
        break;
      }
    }

    return StreakResult(
      currentStreak: currentStreak,
      longestStreak: longestStreak,
    );
  }

  _DayEvaluationState _evaluateDay(
    DailyPrayerLog log,
    Map<String, PrayerEntry> entriesMap,
  ) {
    if (log.isPeriodMode) {
      return _DayEvaluationState.exempted;
    }

    if (log.prayerEntryIds.isEmpty) {
      return _DayEvaluationState.inProgress;
    }

    int completedCount = 0;
    int exemptedCount = 0;
    bool hasMissed = false;
    bool hasPending = false;

    for (final id in log.prayerEntryIds) {
      final entry = entriesMap[id];
      if (entry == null) {
        hasPending = true;
        continue;
      }

      switch (entry.status) {
        case PrayerStatus.completed:
        case PrayerStatus.qadha:
          completedCount++;
          break;
        case PrayerStatus.exempted:
          exemptedCount++;
          break;
        case PrayerStatus.missed:
          hasMissed = true;
          break;
        case PrayerStatus.notStarted:
        case PrayerStatus.inProgress:
          hasPending = true;
          break;
      }
    }

    if (hasMissed) {
      return _DayEvaluationState.failed;
    }

    if (exemptedCount == log.prayerEntryIds.length) {
      return _DayEvaluationState.exempted;
    }

    if ((completedCount + exemptedCount) == log.prayerEntryIds.length &&
        log.prayerEntryIds.length == 5) {
      return _DayEvaluationState.completed;
    }

    if (hasPending) {
      return _DayEvaluationState.inProgress;
    }

    return _DayEvaluationState.failed;
  }

  DateTime _normalizeDate(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

  String _dateKey(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }
}

enum _DayEvaluationState {
  completed,
  exempted,
  inProgress,
  failed,
}
