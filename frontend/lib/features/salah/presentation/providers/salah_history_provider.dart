import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/daily_prayer_log.dart';
import '../../data/models/prayer_entry.dart';
import '../../data/models/prayer_status.dart';
import '../../data/models/prayer_type.dart';
import '../../domain/repositories/salah_repository.dart';
import '../widgets/history_filter_bar.dart';

class SalahHistoryState {
  final DateTime selectedMonth;
  final PrayerType? selectedPrayerType;
  final SortOrder sortOrder;
  final int selectedSegmentTab; // 0: All, 1: Completed, 2: Qadha
  final List<DailyPrayerLog> logs;
  final Map<String, PrayerEntry> entriesMap;
  final int daysTracked;
  final int prayersCompleted;
  final int qadhaCount;
  final int bestStreakDays;
  final bool isLoading;

  const SalahHistoryState({
    required this.selectedMonth,
    this.selectedPrayerType,
    this.sortOrder = SortOrder.newestFirst,
    this.selectedSegmentTab = 0,
    this.logs = const [],
    this.entriesMap = const {},
    this.daysTracked = 0,
    this.prayersCompleted = 0,
    this.qadhaCount = 0,
    this.bestStreakDays = 0,
    this.isLoading = false,
  });

  SalahHistoryState copyWith({
    DateTime? selectedMonth,
    PrayerType? selectedPrayerType,
    SortOrder? sortOrder,
    int? selectedSegmentTab,
    List<DailyPrayerLog>? logs,
    Map<String, PrayerEntry>? entriesMap,
    int? daysTracked,
    int? prayersCompleted,
    int? qadhaCount,
    int? bestStreakDays,
    bool? isLoading,
  }) {
    return SalahHistoryState(
      selectedMonth: selectedMonth ?? this.selectedMonth,
      selectedPrayerType: selectedPrayerType ?? this.selectedPrayerType,
      sortOrder: sortOrder ?? this.sortOrder,
      selectedSegmentTab: selectedSegmentTab ?? this.selectedSegmentTab,
      logs: logs ?? this.logs,
      entriesMap: entriesMap ?? this.entriesMap,
      daysTracked: daysTracked ?? this.daysTracked,
      prayersCompleted: prayersCompleted ?? this.prayersCompleted,
      qadhaCount: qadhaCount ?? this.qadhaCount,
      bestStreakDays: bestStreakDays ?? this.bestStreakDays,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class SalahHistoryNotifier extends StateNotifier<SalahHistoryState> {
  final SalahRepository _repository;

  SalahHistoryNotifier(this._repository)
      : super(SalahHistoryState(
            selectedMonth: DateTime(DateTime.now().year, DateTime.now().month, 1))) {
    loadMonthHistory();
  }

  Future<void> loadMonthHistory({DateTime? month}) async {
    final targetMonth = month ?? state.selectedMonth;
    state = state.copyWith(isLoading: true, selectedMonth: targetMonth);

    try {
      final startOfMonth = DateTime(targetMonth.year, targetMonth.month, 1);
      final endOfMonth = DateTime(targetMonth.year, targetMonth.month + 1, 0);

      final rawLogs = await _repository.getLogsInRange(startOfMonth, endOfMonth);
      final entriesMap = <String, PrayerEntry>{};

      int completedCounter = 0;
      int qadhaCounter = 0;
      int trackedDays = 0;

      for (final log in rawLogs) {
        bool dayHasEntry = false;
        for (final id in log.prayerEntryIds) {
          final entry = await _repository.getPrayerEntry(id);
          if (entry != null) {
            entriesMap[id] = entry;
            dayHasEntry = true;

            if (entry.status == PrayerStatus.completed) {
              completedCounter++;
            } else if (entry.status == PrayerStatus.qadha) {
              qadhaCounter++;
            }
          }
        }
        if (dayHasEntry && !log.isPeriodMode) {
          trackedDays++;
        }
      }

      final streakState = await _repository.getCurrentStreakState();

      state = state.copyWith(
        logs: rawLogs,
        entriesMap: entriesMap,
        daysTracked: trackedDays,
        prayersCompleted: completedCounter + qadhaCounter,
        qadhaCount: qadhaCounter,
        bestStreakDays: streakState.longestStreak,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false);
    }
  }

  void setSelectedMonth(DateTime month) {
    loadMonthHistory(month: month);
  }

  void setPrayerTypeFilter(PrayerType? type) {
    state = state.copyWith(selectedPrayerType: type);
  }

  void setSortOrder(SortOrder sortOrder) {
    state = state.copyWith(sortOrder: sortOrder);
  }

  void setSegmentTab(int index) {
    state = state.copyWith(selectedSegmentTab: index);
  }

  Future<void> refresh() async {
    await loadMonthHistory();
  }
}
