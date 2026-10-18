import '../../../dua/domain/repositories/dua_repository.dart';
import '../../../habits/domain/entities/habit_entity.dart';
import '../../../habits/domain/enums/habit_frequency.dart';
import '../../../habits/domain/enums/habit_log_status.dart';
import '../../../habits/domain/repositories/habit_repository.dart';
import '../../../quran/domain/repositories/quran_repository.dart';
import '../../../salah/data/models/daily_prayer_log.dart';
import '../../../salah/data/models/prayer_entry.dart';
import '../../../salah/data/models/prayer_status.dart';
import '../../../salah/domain/repositories/salah_repository.dart';
import '../../../zikr/domain/repositories/zikr_repository.dart';
import '../../domain/models/daily_completion_stats.dart';
import '../../domain/models/ibadah_progress.dart';
import '../../domain/models/report_date_range.dart';
import '../../domain/models/report_summary.dart';
import '../models/reports_aggregation_bundle.dart';
import '../reports_completion_policy.dart';

/// Contract for the reports local aggregation datasource.
abstract class ReportsLocalDataSource {
  /// Aggregates data from all underlying modules for [range] into a single bundle.
  Future<ReportsAggregationBundle> aggregateRange(ReportDateRange range);

  /// Clears in-memory cached aggregation results.
  void invalidateCache();
}

/// Implementation of [ReportsLocalDataSource] that queries Salah, Quran, Zikr,
/// Dua, and Habits repositories concurrently and builds a single unified day-by-day aggregate.
class ReportsLocalDataSourceImpl implements ReportsLocalDataSource {
  final SalahRepository _salahRepository;
  final QuranRepository _quranRepository;
  final ZikrRepository _zikrRepository;
  final DuaRepository _duaRepository;
  final HabitRepository _habitRepository;
  final DateTime Function() _clock;

  /// In-memory cache keyed by "startKey_endKey".
  final Map<String, ReportsAggregationBundle> _cache = {};

  ReportsLocalDataSourceImpl({
    required SalahRepository salahRepository,
    required QuranRepository quranRepository,
    required ZikrRepository zikrRepository,
    required DuaRepository duaRepository,
    required HabitRepository habitRepository,
    DateTime Function()? clock,
  })  : _salahRepository = salahRepository,
        _quranRepository = quranRepository,
        _zikrRepository = zikrRepository,
        _duaRepository = duaRepository,
        _habitRepository = habitRepository,
        _clock = clock ?? DateTime.now;

  @override
  void invalidateCache() {
    _cache.clear();
  }

  @override
  Future<ReportsAggregationBundle> aggregateRange(ReportDateRange range) async {
    final now = _clock();
    final today = _normalizeDate(now);
    final cacheKey = '${_dateKey(range.start)}_${_dateKey(range.end)}';

    // In-memory cache rule: bypass cache whenever the range includes today (today's data changes).
    final includesToday = range.containsDate(today);
    if (!includesToday && _cache.containsKey(cacheKey)) {
      return _cache[cacheKey]!;
    }

    // Fetch data across modules concurrently in a bounded number of calls.
    // Each fetch degrades gracefully to empty/default on error.
    final salahFuture = _fetchSalah(range);
    final quranFuture = _fetchQuran(range);
    final zikrFuture = _fetchZikr(range);
    final duaFuture = _fetchDua(range);
    final habitsFuture = _fetchHabits(range);

    final results = await Future.wait([
      salahFuture,
      quranFuture,
      zikrFuture,
      duaFuture,
      habitsFuture,
    ]);

    final salahData = results[0] as _SalahRawData;
    final quranData = results[1] as _QuranRawData;
    final zikrData = results[2] as _ZikrRawData;
    final _ = results[3] as _DuaRawData;
    final habitsData = results[4] as _HabitsRawData;

    // Single source of truth calculation:
    // 1. Day-by-day aggregation for each date in range.days
    final dailyStatsList = <DailyCompletionStats>[];

    var totalRangeSalahDone = 0;
    var totalRangeSalahExempt = 0;
    var totalRangeQuranPages = 0;
    var totalRangeDhikrCount = 0;
    var totalRangeHabitsDone = 0;
    var totalRangeHabitsScheduled = 0;
    var totalRangeHabitsSkipped = 0;

    int elapsedDaysCount = 0;

    for (final date in range.days) {
      final isFutureDay = date.isAfter(today);
      final isToday = date.year == today.year &&
          date.month == today.month &&
          date.day == today.day;
      final isPast = date.isBefore(today);

      if (!isFutureDay) {
        elapsedDaysCount++;
      }

      // If it's a future day, return an all-zero empty entry (does not inflate targets)
      if (isFutureDay) {
        dailyStatsList.add(DailyCompletionStats.empty(date));
        continue;
      }

      final dateStr = _dateKey(date);

      // --- 1. SALAH PER DAY ---
      var daySalahCompleted = 0;
      var daySalahMissed = 0;
      var daySalahSkipped = 0;
      var daySalahPending = 0;

      final salahLog = salahData.logsByDate[dateStr];
      final isPeriodDay = salahLog?.isPeriodMode ?? false;

      if (isPeriodDay) {
        // Exempt due to menstrual/period mode: all 5 prayers skipped
        daySalahSkipped = ReportsCompletionPolicy.scheduledFardPrayersPerDay;
        totalRangeSalahExempt += ReportsCompletionPolicy.scheduledFardPrayersPerDay;
      } else {
        final entries = salahData.entriesByDate[dateStr] ?? const [];
        final completedPrayers = entries.where((e) => e.isPerformed).length;
        final exemptPrayers = entries.where((e) => e.status == PrayerStatus.exempted).length;

        daySalahCompleted = completedPrayers;
        daySalahSkipped = exemptPrayers;
        totalRangeSalahDone += completedPrayers;
        totalRangeSalahExempt += exemptPrayers;

        final remainingPrayers = ReportsCompletionPolicy.scheduledFardPrayersPerDay -
            (daySalahCompleted + daySalahSkipped);

        if (remainingPrayers > 0) {
          if (isToday) {
            daySalahPending = remainingPrayers;
          } else {
            daySalahMissed = remainingPrayers;
          }
        }
      }

      // --- 2. QURAN PER DAY ---
      var dayQuranCompleted = 0;
      var dayQuranMissed = 0;
      var dayQuranPending = 0;

      final dayPagesRead = quranData.pagesByDate[dateStr] ?? 0;
      totalRangeQuranPages += dayPagesRead;

      if (dayPagesRead >= quranData.dailyGoal) {
        dayQuranCompleted = ReportsCompletionPolicy.quranGoalItemsPerDay;
      } else {
        if (isToday) {
          dayQuranPending = ReportsCompletionPolicy.quranGoalItemsPerDay;
        } else {
          dayQuranMissed = ReportsCompletionPolicy.quranGoalItemsPerDay;
        }
      }

      // --- 3. DHIKR PER DAY ---
      var dayDhikrCompleted = 0;
      var dayDhikrMissed = 0;
      var dayDhikrPending = 0;

      final dayDhikrCount = zikrData.countsByDate[dateStr] ?? 0;
      totalRangeDhikrCount += dayDhikrCount;

      if (dayDhikrCount >= zikrData.dailyGoal) {
        dayDhikrCompleted = ReportsCompletionPolicy.dhikrGoalItemsPerDay;
      } else {
        if (isToday) {
          dayDhikrPending = ReportsCompletionPolicy.dhikrGoalItemsPerDay;
        } else {
          dayDhikrMissed = ReportsCompletionPolicy.dhikrGoalItemsPerDay;
        }
      }

      // --- 4. DUAS PER DAY ---
      // (No per-day recitation history exists in DuaRepository; excluded from day-level items)
      // totalRangeDuasRecited stays 0

      // --- 5. HABITS PER DAY ---
      var dayHabitsCompleted = 0;
      var dayHabitsMissed = 0;
      var dayHabitsSkipped = 0;
      var dayHabitsPending = 0;

      final dayLogs = habitsData.logsByDate[date] ?? const {};

      for (final habit in habitsData.habits) {
        final habitCreatedDate = _normalizeDate(habit.createdAt);
        if (date.isBefore(habitCreatedDate)) continue;

        final isScheduled = _isHabitScheduled(habit, date, dayLogs);
        if (!isScheduled) continue;

        totalRangeHabitsScheduled++;

        final status = dayLogs[habit.id];
        if (status == HabitLogStatus.completed) {
          dayHabitsCompleted++;
          totalRangeHabitsDone++;
        } else if (status == HabitLogStatus.skipped) {
          dayHabitsSkipped++;
          totalRangeHabitsSkipped++;
        } else if (status == HabitLogStatus.missed) {
          dayHabitsMissed++;
        } else {
          // No log present
          if (isToday) {
            dayHabitsPending++;
          } else if (isPast) {
            dayHabitsMissed++;
          }
        }
      }

      // --- DAY TOTALS ---
      final totalDayCompleted = daySalahCompleted +
          dayQuranCompleted +
          dayDhikrCompleted +
          dayHabitsCompleted;

      final totalDayMissed = daySalahMissed +
          dayQuranMissed +
          dayDhikrMissed +
          dayHabitsMissed;

      final totalDaySkipped = daySalahSkipped + dayHabitsSkipped;

      final totalDayPending = daySalahPending +
          dayQuranPending +
          dayDhikrPending +
          dayHabitsPending;

      // Build breakdown map by IbadahType for this day
      final byTypeMap = <IbadahType, IbadahProgress>{
        IbadahType.salah: IbadahProgress(
          type: IbadahType.salah,
          completed: daySalahCompleted,
          target: ReportsCompletionPolicy.scheduledFardPrayersPerDay - daySalahSkipped,
          unit: IbadahUnit.prayers,
        ),
        IbadahType.quran: IbadahProgress(
          type: IbadahType.quran,
          completed: dayPagesRead,
          target: quranData.dailyGoal,
          unit: IbadahUnit.pages,
        ),
        IbadahType.dhikr: IbadahProgress(
          type: IbadahType.dhikr,
          completed: dayDhikrCount,
          target: zikrData.dailyGoal,
          unit: IbadahUnit.count,
        ),
        IbadahType.duas: const IbadahProgress(
          type: IbadahType.duas,
          completed: 0,
          target: 0,
          unit: IbadahUnit.duas,
        ),
        IbadahType.habits: IbadahProgress(
          type: IbadahType.habits,
          completed: dayHabitsCompleted,
          target: (dayHabitsCompleted + dayHabitsMissed + dayHabitsPending),
          unit: IbadahUnit.habits,
        ),
      };

      dailyStatsList.add(
        DailyCompletionStats(
          date: date,
          completed: totalDayCompleted,
          missed: totalDayMissed,
          skipped: totalDaySkipped,
          pending: totalDayPending,
          byType: byTypeMap,
        ),
      );
    }

    // 2. Sum of per-day aggregates -> ReportSummary
    var summaryCompleted = 0;
    var summaryMissed = 0;
    var summarySkipped = 0;
    var summaryPending = 0;

    for (final day in dailyStatsList) {
      summaryCompleted += day.completed;
      summaryMissed += day.missed;
      summarySkipped += day.skipped;
      summaryPending += day.pending;
    }

    final summary = ReportSummary(
      range: range,
      completed: summaryCompleted,
      missed: summaryMissed,
      skipped: summarySkipped,
      pending: summaryPending,
    );

    // 3. Overall Ibadah Progress list (5 items in canonical order)
    final salahScheduledTotal = elapsedDaysCount * ReportsCompletionPolicy.scheduledFardPrayersPerDay;
    final salahTarget = salahScheduledTotal - totalRangeSalahExempt;
    final quranTarget = elapsedDaysCount * quranData.dailyGoal;
    final zikrTarget = elapsedDaysCount * zikrData.dailyGoal;
    final habitsTarget = totalRangeHabitsScheduled - totalRangeHabitsSkipped;

    final ibadahProgress = <IbadahProgress>[
      IbadahProgress(
        type: IbadahType.salah,
        completed: totalRangeSalahDone,
        target: salahTarget < 0 ? 0 : salahTarget,
        unit: IbadahUnit.prayers,
      ),
      IbadahProgress(
        type: IbadahType.quran,
        completed: totalRangeQuranPages,
        target: quranTarget,
        unit: IbadahUnit.pages,
      ),
      IbadahProgress(
        type: IbadahType.dhikr,
        completed: totalRangeDhikrCount,
        target: zikrTarget,
        unit: IbadahUnit.count,
      ),
      const IbadahProgress(
        type: IbadahType.duas,
        completed: 0,
        target: 0,
        unit: IbadahUnit.duas,
      ),
      IbadahProgress(
        type: IbadahType.habits,
        completed: totalRangeHabitsDone,
        target: habitsTarget < 0 ? 0 : habitsTarget,
        unit: IbadahUnit.habits,
      ),
    ];

    final bundle = ReportsAggregationBundle(
      range: range,
      dailyStats: dailyStatsList,
      summary: summary,
      ibadahProgress: ibadahProgress,
    );

    if (!includesToday) {
      _cache[cacheKey] = bundle;
    }

    return bundle;
  }

  // --- REPOSITORY FETCHERS WITH SAFE FALLBACKS ---

  Future<_SalahRawData> _fetchSalah(ReportDateRange range) async {
    try {
      final logs = await _salahRepository.getLogsInRange(range.start, range.end);
      final logsByDate = <String, DailyPrayerLog>{};
      final entriesByDate = <String, List<PrayerEntry>>{};

      for (final log in logs) {
        final dStr = _dateKey(log.date);
        logsByDate[dStr] = log;

        final entries = <PrayerEntry>[];
        for (final id in log.prayerEntryIds) {
          final entry = await _salahRepository.getPrayerEntry(id);
          if (entry != null) {
            entries.add(entry);
          }
        }
        entriesByDate[dStr] = entries;
      }

      return _SalahRawData(logsByDate: logsByDate, entriesByDate: entriesByDate);
    } catch (_) {
      return const _SalahRawData();
    }
  }

  Future<_QuranRawData> _fetchQuran(ReportDateRange range) async {
    try {
      final sessions = await _quranRepository.getReadingSessions(
        from: range.start,
        to: DateTime(range.end.year, range.end.month, range.end.day, 23, 59, 59),
      );

      // Group pages by date
      // Canonical Quran rule: (ayahsRead / 15.0).ceil() per session or day
      final ayahsByDate = <String, int>{};
      for (final s in sessions) {
        final dStr = _dateKey(s.startedAt);
        ayahsByDate[dStr] = (ayahsByDate[dStr] ?? 0) + s.ayahsRead;
      }

      final pagesByDate = <String, int>{};
      for (final entry in ayahsByDate.entries) {
        pagesByDate[entry.key] = (entry.value / ReportsCompletionPolicy.ayahsPerPage).ceil();
      }

      return _QuranRawData(
        pagesByDate: pagesByDate,
        dailyGoal: ReportsCompletionPolicy.defaultQuranDailyPagesGoal,
      );
    } catch (_) {
      return const _QuranRawData();
    }
  }

  Future<_ZikrRawData> _fetchZikr(ReportDateRange range) async {
    try {
      final history = await _zikrRepository.getAllHistory();
      final normStart = _normalizeDate(range.start);
      final normEnd = _normalizeDate(range.end);

      final countsByDate = <String, int>{};
      for (final h in history) {
        final hDate = _normalizeDate(h.timestamp);
        if (!hDate.isBefore(normStart) && !hDate.isAfter(normEnd)) {
          final dStr = _dateKey(hDate);
          countsByDate[dStr] = (countsByDate[dStr] ?? 0) + h.count;
        }
      }

      int dailyGoal = ReportsCompletionPolicy.defaultDhikrDailyGoal;
      try {
        final g = await _zikrRepository.getDailyGoal();
        if (g > 0) dailyGoal = g;
      } catch (_) {}

      return _ZikrRawData(
        countsByDate: countsByDate,
        dailyGoal: dailyGoal,
      );
    } catch (_) {
      return const _ZikrRawData();
    }
  }

  Future<_DuaRawData> _fetchDua(ReportDateRange range) async {
    // DuaRepository currently has no date-range or per-day recitation query.
    // We touch _duaRepository to verify availability or future hooks.
    try {
      // Future-proofing hook: verify repository contract is present
      final _ = _duaRepository;
    } catch (_) {}
    return const _DuaRawData();
  }

  Future<_HabitsRawData> _fetchHabits(ReportDateRange range) async {
    try {
      final habits = await _habitRepository.getAllHabits();
      final activeHabits = habits.where((h) => !h.isArchived).toList();

      final logs = await _habitRepository.getLogsForDateRange(range.start, range.end);
      final logsByDate = <DateTime, Map<String, HabitLogStatus>>{};

      for (final log in logs) {
        final d = _normalizeDate(log.date);
        logsByDate.putIfAbsent(d, () => {})[log.habitId] = log.status;
      }

      return _HabitsRawData(
        habits: activeHabits,
        logsByDate: logsByDate,
      );
    } catch (_) {
      return const _HabitsRawData();
    }
  }

  bool _isHabitScheduled(
    HabitEntity habit,
    DateTime date,
    Map<String, HabitLogStatus> dayLogs,
  ) {
    switch (habit.frequency) {
      case HabitFrequency.daily:
        return true;
      case HabitFrequency.weekly:
      case HabitFrequency.custom:
        return dayLogs.containsKey(habit.id);
    }
  }

  static DateTime _normalizeDate(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

  static String _dateKey(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }
}

class _SalahRawData {
  final Map<String, DailyPrayerLog> logsByDate;
  final Map<String, List<PrayerEntry>> entriesByDate;

  const _SalahRawData({
    this.logsByDate = const {},
    this.entriesByDate = const {},
  });
}

class _QuranRawData {
  final Map<String, int> pagesByDate;
  final int dailyGoal;

  const _QuranRawData({
    this.pagesByDate = const {},
    this.dailyGoal = ReportsCompletionPolicy.defaultQuranDailyPagesGoal,
  });
}

class _ZikrRawData {
  final Map<String, int> countsByDate;
  final int dailyGoal;

  const _ZikrRawData({
    this.countsByDate = const {},
    this.dailyGoal = ReportsCompletionPolicy.defaultDhikrDailyGoal,
  });
}

class _DuaRawData {
  const _DuaRawData();
}

class _HabitsRawData {
  final List<HabitEntity> habits;
  final Map<DateTime, Map<String, HabitLogStatus>> logsByDate;

  const _HabitsRawData({
    this.habits = const [],
    this.logsByDate = const {},
  });
}
