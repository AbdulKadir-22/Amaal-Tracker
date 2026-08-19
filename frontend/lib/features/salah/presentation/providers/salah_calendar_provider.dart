import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/daily_prayer_log.dart';
import '../../data/models/prayer_entry.dart';
import '../../data/models/prayer_status.dart';
import '../../data/models/prayer_type.dart';
import '../../domain/repositories/salah_repository.dart';

class SalahCalendarState {
  final DateTime selectedMonth;
  final DateTime selectedDate;
  final PrayerType? selectedPrayerType;
  final bool isPeriodBannerDismissed;
  final List<DailyPrayerLog> logs;
  final Map<String, PrayerEntry> entriesMap;
  final int daysCompleted;
  final int daysPartial;
  final int daysMissed;
  final int periodModeDays;
  final int noDataDays;
  final bool isLoading;

  const SalahCalendarState({
    required this.selectedMonth,
    required this.selectedDate,
    this.selectedPrayerType,
    this.isPeriodBannerDismissed = false,
    this.logs = const [],
    this.entriesMap = const {},
    this.daysCompleted = 0,
    this.daysPartial = 0,
    this.daysMissed = 0,
    this.periodModeDays = 0,
    this.noDataDays = 0,
    this.isLoading = false,
  });

  SalahCalendarState copyWith({
    DateTime? selectedMonth,
    DateTime? selectedDate,
    PrayerType? selectedPrayerType,
    bool? isPeriodBannerDismissed,
    List<DailyPrayerLog>? logs,
    Map<String, PrayerEntry>? entriesMap,
    int? daysCompleted,
    int? daysPartial,
    int? daysMissed,
    int? periodModeDays,
    int? noDataDays,
    bool? isLoading,
  }) {
    return SalahCalendarState(
      selectedMonth: selectedMonth ?? this.selectedMonth,
      selectedDate: selectedDate ?? this.selectedDate,
      selectedPrayerType: selectedPrayerType ?? this.selectedPrayerType,
      isPeriodBannerDismissed: isPeriodBannerDismissed ?? this.isPeriodBannerDismissed,
      logs: logs ?? this.logs,
      entriesMap: entriesMap ?? this.entriesMap,
      daysCompleted: daysCompleted ?? this.daysCompleted,
      daysPartial: daysPartial ?? this.daysPartial,
      daysMissed: daysMissed ?? this.daysMissed,
      periodModeDays: periodModeDays ?? this.periodModeDays,
      noDataDays: noDataDays ?? this.noDataDays,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class SalahCalendarNotifier extends StateNotifier<SalahCalendarState> {
  final SalahRepository _repository;

  SalahCalendarNotifier(this._repository)
      : super(SalahCalendarState(
          selectedMonth: DateTime.now(),
          selectedDate: DateTime.now(),
        )) {
    loadCalendarData();
  }

  Future<void> loadCalendarData({DateTime? month}) async {
    final targetMonth = month ?? state.selectedMonth;
    state = state.copyWith(isLoading: true, selectedMonth: targetMonth);

    try {
      final startOfMonth = DateTime(targetMonth.year, targetMonth.month, 1);
      final endOfMonth = DateTime(targetMonth.year, targetMonth.month + 1, 0);
      final totalDays = endOfMonth.day;

      final rawLogs = await _repository.getLogsInRange(startOfMonth, endOfMonth);
      final entriesMap = <String, PrayerEntry>{};

      int completedDays = 0;
      int partialDays = 0;
      int missedDays = 0;
      int periodDays = 0;
      int trackedDaysCount = 0;

      final logsByDay = <int, DailyPrayerLog>{};
      for (final log in rawLogs) {
        logsByDay[log.date.day] = log;
        for (final id in log.prayerEntryIds) {
          final entry = await _repository.getPrayerEntry(id);
          if (entry != null) {
            entriesMap[id] = entry;
          }
        }
      }

      for (int day = 1; day <= totalDays; day++) {
        final log = logsByDay[day];
        if (log == null) continue;

        trackedDaysCount++;
        if (log.isPeriodMode) {
          periodDays++;
          continue;
        }

        final dayEntries = <PrayerEntry>[];
        for (final id in log.prayerEntryIds) {
          final entry = entriesMap[id];
          if (entry != null) dayEntries.add(entry);
        }

        if (dayEntries.isEmpty) continue;

        int doneCount = 0;
        int missCount = 0;
        for (final e in dayEntries) {
          if (e.status == PrayerStatus.completed || e.status == PrayerStatus.qadha) {
            doneCount++;
          } else if (e.status == PrayerStatus.missed) {
            missCount++;
          }
        }

        final total = dayEntries.length;
        if (doneCount == total && total > 0) {
          completedDays++;
        } else if (doneCount > 0) {
          partialDays++;
        } else if (missCount > 0) {
          missedDays++;
        }
      }

      final noDataCount = totalDays - trackedDaysCount;

      state = state.copyWith(
        logs: rawLogs,
        entriesMap: entriesMap,
        daysCompleted: completedDays,
        daysPartial: partialDays,
        daysMissed: missedDays,
        periodModeDays: periodDays,
        noDataDays: noDataCount < 0 ? 0 : noDataCount,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false);
    }
  }

  void setSelectedMonth(DateTime month) {
    state = state.copyWith(selectedDate: DateTime(month.year, month.month, 1));
    loadCalendarData(month: month);
  }

  void setSelectedDate(DateTime date) {
    state = state.copyWith(selectedDate: date);
  }

  void setPrayerTypeFilter(PrayerType? type) {
    state = state.copyWith(selectedPrayerType: type);
  }

  void dismissPeriodBanner() {
    state = state.copyWith(isPeriodBannerDismissed: true);
  }

  Future<void> refresh() async {
    await loadCalendarData();
  }
}
