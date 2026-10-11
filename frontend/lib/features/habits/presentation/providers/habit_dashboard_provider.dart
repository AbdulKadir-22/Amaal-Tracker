import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/di/providers.dart' show dayRolloverProvider;
import '../../domain/entities/habit_entity.dart';
import '../../domain/entities/habit_log_entity.dart';
import '../../domain/enums/habit_frequency.dart';
import '../../domain/enums/habit_log_status.dart';
import '../../domain/repositories/habit_repository.dart';
import '../../domain/usecases/calculate_overall_streak_usecase.dart';
import 'habit_log_provider.dart';
import 'habit_provider.dart';

enum HabitFilter { all, daily, weekly, personal }

class HabitDashboardState {
  final List<HabitEntity> allHabits;
  final List<HabitEntity> filteredHabits;
  final HabitFilter activeFilter;
  final Map<String, HabitLogStatus> todayStatusByHabitId;
  final int completedToday;
  final int totalToday;
  final int completionPercent;
  final int currentStreak;
  final bool isLoading;
  final String? errorMessage;

  const HabitDashboardState({
    this.allHabits = const [],
    this.filteredHabits = const [],
    this.activeFilter = HabitFilter.all,
    this.todayStatusByHabitId = const {},
    this.completedToday = 0,
    this.totalToday = 0,
    this.completionPercent = 0,
    this.currentStreak = 0,
    this.isLoading = false,
    this.errorMessage,
  });

  HabitDashboardState copyWith({
    List<HabitEntity>? allHabits,
    List<HabitEntity>? filteredHabits,
    HabitFilter? activeFilter,
    Map<String, HabitLogStatus>? todayStatusByHabitId,
    int? completedToday,
    int? totalToday,
    int? completionPercent,
    int? currentStreak,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return HabitDashboardState(
      allHabits: allHabits ?? this.allHabits,
      filteredHabits: filteredHabits ?? this.filteredHabits,
      activeFilter: activeFilter ?? this.activeFilter,
      todayStatusByHabitId: todayStatusByHabitId ?? this.todayStatusByHabitId,
      completedToday: completedToday ?? this.completedToday,
      totalToday: totalToday ?? this.totalToday,
      completionPercent: completionPercent ?? this.completionPercent,
      currentStreak: currentStreak ?? this.currentStreak,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class HabitDashboardNotifier extends StateNotifier<HabitDashboardState> {
  final HabitRepository _repository;
  final Ref _ref;
  final CalculateOverallStreakUsecase _streakUsecase;

  HabitDashboardNotifier(
    this._repository,
    this._ref, {
    CalculateOverallStreakUsecase streakUsecase =
        const CalculateOverallStreakUsecase(),
  }) : _streakUsecase = streakUsecase,
       super(const HabitDashboardState()) {
    loadDashboard();
  }

  static List<HabitEntity> filterHabits(
    List<HabitEntity> habits,
    HabitFilter filter,
  ) {
    switch (filter) {
      case HabitFilter.all:
        return habits;
      case HabitFilter.daily:
        return habits
            .where((h) => h.frequency == HabitFrequency.daily)
            .toList();
      case HabitFilter.weekly:
        return habits
            .where((h) => h.frequency == HabitFrequency.weekly)
            .toList();
      case HabitFilter.personal:
        return habits
            .where((h) => h.category.toLowerCase().trim() == 'personal')
            .toList();
    }
  }

  void setFilter(HabitFilter filter) {
    final filtered = filterHabits(state.allHabits, filter);
    state = state.copyWith(activeFilter: filter, filteredHabits: filtered);
  }

  Future<void> loadDashboard() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final rangeStart = today.subtract(const Duration(days: 60));

      final activeHabits = await _repository.getActiveHabits();
      final logsInRange = await _repository.getLogsForDateRange(
        rangeStart,
        today,
      );

      final todayMap = <String, HabitLogStatus>{};
      for (final log in logsInRange) {
        final logDay = DateTime(log.date.year, log.date.month, log.date.day);
        if (logDay == today) {
          todayMap[log.habitId] = log.status;
        }
      }

      int completed = 0;
      for (final habit in activeHabits) {
        if (todayMap[habit.id] == HabitLogStatus.completed) {
          completed++;
        }
      }

      final total = activeHabits.length;
      final percent = total > 0 ? ((completed / total) * 100).round() : 0;
      final streak = _streakUsecase(
        activeHabits: activeHabits,
        logs: logsInRange,
        referenceDate: now,
      );

      final filtered = filterHabits(activeHabits, state.activeFilter);

      if (!mounted) return;
      state = state.copyWith(
        allHabits: activeHabits,
        filteredHabits: filtered,
        todayStatusByHabitId: todayMap,
        completedToday: completed,
        totalToday: total,
        completionPercent: percent,
        currentStreak: streak,
        isLoading: false,
        clearError: true,
      );
    } catch (e) {
      if (!mounted) return;
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  Future<void> refresh() async {
    await loadDashboard();
  }

  Future<void> toggleHabitCompletion(String habitId) async {
    final previousStatus = state.todayStatusByHabitId[habitId];
    final isAlreadyCompleted = previousStatus == HabitLogStatus.completed;

    // Optimistic state calculation
    final newMap = Map<String, HabitLogStatus>.from(state.todayStatusByHabitId);
    if (isAlreadyCompleted) {
      newMap.remove(habitId);
    } else {
      newMap[habitId] = HabitLogStatus.completed;
    }

    int completed = 0;
    for (final habit in state.allHabits) {
      if (newMap[habit.id] == HabitLogStatus.completed) {
        completed++;
      }
    }

    final total = state.totalToday;
    final percent = total > 0 ? ((completed / total) * 100).round() : 0;

    final oldState = state;
    state = state.copyWith(
      todayStatusByHabitId: newMap,
      completedToday: completed,
      completionPercent: percent,
    );

    try {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);

      if (isAlreadyCompleted) {
        await _repository.unlogHabit(habitId, today);
      } else {
        final log = HabitLogEntity(
          id: '${habitId}_${today.millisecondsSinceEpoch}',
          habitId: habitId,
          date: today,
          status: HabitLogStatus.completed,
          timestamp: now,
        );
        await _repository.logHabit(log);
      }

      // Re-sync todayHabitLogsProvider if active
      _ref.read(todayHabitLogsProvider.notifier).loadTodayLogs();
    } catch (e) {
      // Rollback on failure
      state = oldState.copyWith(
        errorMessage: 'Failed to update habit: ${e.toString()}',
      );
    }
  }
}

final habitDashboardProvider =
    StateNotifierProvider<HabitDashboardNotifier, HabitDashboardState>((ref) {
      // Listen to day rollover and trigger reload on midnight
      ref.watch(dayRolloverProvider);
      final repo = ref.watch(habitRepositoryProvider);
      return HabitDashboardNotifier(repo, ref);
    });
