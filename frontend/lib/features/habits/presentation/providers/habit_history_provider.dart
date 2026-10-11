import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/di/providers.dart' show dayRolloverProvider;
import '../../domain/entities/habit_entity.dart';
import '../../domain/entities/habit_log_entity.dart';
import '../../domain/enums/habit_log_status.dart';
import '../../domain/repositories/habit_repository.dart';
import 'habit_provider.dart';

class HabitHistoryState {
  final HabitEntity? habit;
  final DateTime selectedMonth;
  final Map<int, HabitLogStatus> statusByDay;
  final int monthCompleted;
  final int monthMissed;
  final int monthSkipped;
  final int monthCompletionPercent;
  final List<HabitLogEntity> recentActivity;
  final bool isLoading;
  final String? errorMessage;

  const HabitHistoryState({
    this.habit,
    required this.selectedMonth,
    this.statusByDay = const {},
    this.monthCompleted = 0,
    this.monthMissed = 0,
    this.monthSkipped = 0,
    this.monthCompletionPercent = 0,
    this.recentActivity = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  HabitHistoryState copyWith({
    HabitEntity? habit,
    DateTime? selectedMonth,
    Map<int, HabitLogStatus>? statusByDay,
    int? monthCompleted,
    int? monthMissed,
    int? monthSkipped,
    int? monthCompletionPercent,
    List<HabitLogEntity>? recentActivity,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return HabitHistoryState(
      habit: habit ?? this.habit,
      selectedMonth: selectedMonth ?? this.selectedMonth,
      statusByDay: statusByDay ?? this.statusByDay,
      monthCompleted: monthCompleted ?? this.monthCompleted,
      monthMissed: monthMissed ?? this.monthMissed,
      monthSkipped: monthSkipped ?? this.monthSkipped,
      monthCompletionPercent:
          monthCompletionPercent ?? this.monthCompletionPercent,
      recentActivity: recentActivity ?? this.recentActivity,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class HabitHistoryNotifier extends StateNotifier<HabitHistoryState> {
  final String habitId;
  final HabitRepository _repository;

  HabitHistoryNotifier(this.habitId, this._repository)
    : super(
        HabitHistoryState(
          selectedMonth: DateTime(DateTime.now().year, DateTime.now().month, 1),
          isLoading: true,
        ),
      ) {
    loadMonth(state.selectedMonth);
  }

  Future<void> loadMonth(DateTime month) async {
    state = state.copyWith(
      isLoading: true,
      selectedMonth: month,
      clearError: true,
    );
    try {
      final habit = await _repository.getHabitById(habitId);
      final monthStart = DateTime(month.year, month.month, 1);
      final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
      final monthEnd = DateTime(month.year, month.month, daysInMonth);

      final monthLogs = await _repository.getLogsForDateRange(
        monthStart,
        monthEnd,
      );
      final habitMonthLogs = monthLogs
          .where((l) => l.habitId == habitId)
          .toList();

      final allLogs = await _repository.getLogsForHabit(habitId);
      final sortedLogs = List<HabitLogEntity>.from(allLogs)
        ..sort((a, b) => b.date.compareTo(a.date));
      final recentLogs = sortedLogs.take(20).toList();

      final statusByDay = <int, HabitLogStatus>{};
      int completed = 0;
      int missed = 0;
      int skipped = 0;

      final now = DateTime.now();

      for (final log in habitMonthLogs) {
        statusByDay[log.date.day] = log.status;
        switch (log.status) {
          case HabitLogStatus.completed:
            completed++;
            break;
          case HabitLogStatus.missed:
            missed++;
            break;
          case HabitLogStatus.skipped:
            skipped++;
            break;
        }
      }

      // Elapsed scheduled days in the month (capped at today if current month)
      int elapsedDays = daysInMonth;
      if (month.year == now.year && month.month == now.month) {
        elapsedDays = now.day;
      } else if (month.isAfter(now)) {
        elapsedDays = 0;
      }

      final completionPercent = elapsedDays > 0
          ? ((completed / elapsedDays) * 100).round()
          : 0;

      if (!mounted) return;
      state = HabitHistoryState(
        habit: habit,
        selectedMonth: monthStart,
        statusByDay: statusByDay,
        monthCompleted: completed,
        monthMissed: missed,
        monthSkipped: skipped,
        monthCompletionPercent: completionPercent,
        recentActivity: recentLogs,
        isLoading: false,
      );
    } catch (e) {
      if (!mounted) return;
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  void previousMonth() {
    final cur = state.selectedMonth;
    final prev = DateTime(cur.year, cur.month - 1, 1);
    loadMonth(prev);
  }

  void nextMonth() {
    final now = DateTime.now();
    final cur = state.selectedMonth;
    // Block navigating beyond current month
    if (cur.year > now.year ||
        (cur.year == now.year && cur.month >= now.month)) {
      return;
    }
    final next = DateTime(cur.year, cur.month + 1, 1);
    loadMonth(next);
  }

  void selectMonth(DateTime month) {
    loadMonth(DateTime(month.year, month.month, 1));
  }

  Future<void> refresh() async {
    await loadMonth(state.selectedMonth);
  }
}

final habitHistoryProvider =
    StateNotifierProvider.family<
      HabitHistoryNotifier,
      HabitHistoryState,
      String
    >((ref, habitId) {
      ref.watch(dayRolloverProvider);
      final repo = ref.watch(habitRepositoryProvider);
      return HabitHistoryNotifier(habitId, repo);
    });
