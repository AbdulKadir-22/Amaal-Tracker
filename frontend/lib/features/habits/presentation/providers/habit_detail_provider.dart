import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/di/providers.dart' show dayRolloverProvider;
import '../../domain/entities/habit_entity.dart';
import '../../domain/entities/habit_log_entity.dart';
import '../../domain/enums/habit_log_status.dart';
import '../../domain/repositories/habit_repository.dart';
import '../../domain/usecases/calculate_habit_streak_usecase.dart';
import 'habit_dashboard_provider.dart';
import 'habit_provider.dart';

class HabitDetailState {
  final HabitEntity? habit;
  final bool isArchived;
  final List<HabitLogEntity> recentLogs;
  final Map<DateTime, HabitLogStatus> statusByDate;
  final int currentStreak;
  final int longestStreak;
  final int weeklyCompleted;
  final int weeklyMissed;
  final int weeklyCompletionPercent;
  final bool isLoading;
  final String? errorMessage;

  const HabitDetailState({
    this.habit,
    this.isArchived = false,
    this.recentLogs = const [],
    this.statusByDate = const {},
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.weeklyCompleted = 0,
    this.weeklyMissed = 0,
    this.weeklyCompletionPercent = 0,
    this.isLoading = false,
    this.errorMessage,
  });

  HabitDetailState copyWith({
    HabitEntity? habit,
    bool? isArchived,
    List<HabitLogEntity>? recentLogs,
    Map<DateTime, HabitLogStatus>? statusByDate,
    int? currentStreak,
    int? longestStreak,
    int? weeklyCompleted,
    int? weeklyMissed,
    int? weeklyCompletionPercent,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return HabitDetailState(
      habit: habit ?? this.habit,
      isArchived: isArchived ?? this.isArchived,
      recentLogs: recentLogs ?? this.recentLogs,
      statusByDate: statusByDate ?? this.statusByDate,
      currentStreak: currentStreak ?? this.currentStreak,
      longestStreak: longestStreak ?? this.longestStreak,
      weeklyCompleted: weeklyCompleted ?? this.weeklyCompleted,
      weeklyMissed: weeklyMissed ?? this.weeklyMissed,
      weeklyCompletionPercent:
          weeklyCompletionPercent ?? this.weeklyCompletionPercent,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class HabitDetailNotifier extends StateNotifier<HabitDetailState> {
  final String habitId;
  final HabitRepository _repository;
  final Ref _ref;
  final CalculateHabitStreakUsecase _streakUsecase;

  HabitDetailNotifier(
    this.habitId,
    this._repository,
    this._ref, {
    CalculateHabitStreakUsecase streakUsecase =
        const CalculateHabitStreakUsecase(),
  }) : _streakUsecase = streakUsecase,
       super(const HabitDetailState(isLoading: true)) {
    load(habitId);
  }

  Future<void> load(String id) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final habit = await _repository.getHabitById(id);
      if (habit == null) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: 'Habit not found',
        );
        return;
      }

      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);

      final allLogs = await _repository.getLogsForHabit(id);
      final recentLogs = allLogs.take(30).toList();

      // Current week status: Monday to Sunday
      // DateTime.weekday: 1 = Mon, 7 = Sun
      final monday = today.subtract(Duration(days: today.weekday - 1));
      final statusByDate = <DateTime, HabitLogStatus>{};

      for (final log in allLogs) {
        final d = DateTime(log.date.year, log.date.month, log.date.day);
        statusByDate[d] = log.status;
      }

      int weeklyCompleted = 0;
      int weeklyMissed = 0;
      int elapsedDaysThisWeek = 0;

      for (int i = 0; i < 7; i++) {
        final day = monday.add(Duration(days: i));
        if (day.isAfter(today)) continue;
        elapsedDaysThisWeek++;
        final s = statusByDate[day];
        if (s == HabitLogStatus.completed) {
          weeklyCompleted++;
        } else if (s == HabitLogStatus.missed) {
          weeklyMissed++;
        }
      }

      final weeklyPercent = elapsedDaysThisWeek > 0
          ? ((weeklyCompleted / elapsedDaysThisWeek) * 100).round()
          : 0;

      final streakRes = _streakUsecase(
        habit: habit,
        logs: allLogs,
        referenceDate: now,
      );

      state = HabitDetailState(
        habit: habit,
        isArchived: habit.isArchived,
        recentLogs: recentLogs,
        statusByDate: statusByDate,
        currentStreak: streakRes.currentStreak,
        longestStreak: streakRes.longestStreak,
        weeklyCompleted: weeklyCompleted,
        weeklyMissed: weeklyMissed,
        weeklyCompletionPercent: weeklyPercent,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  Future<void> refresh() async {
    await load(habitId);
  }

  Future<bool> archiveHabit() async {
    try {
      await _repository.archiveHabit(habitId);
      await refresh();
      _ref.read(habitDashboardProvider.notifier).refresh();
      return true;
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
      return false;
    }
  }

  Future<bool> unarchiveHabit() async {
    try {
      await _repository.unarchiveHabit(habitId);
      await refresh();
      _ref.read(habitDashboardProvider.notifier).refresh();
      return true;
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
      return false;
    }
  }

  Future<bool> deleteHabit() async {
    try {
      await _repository.deleteHabit(habitId);
      _ref.read(habitDashboardProvider.notifier).refresh();
      return true;
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
      return false;
    }
  }

  Future<void> setReminderEnabled(bool enabled) async {
    final habit = state.habit;
    if (habit == null) return;
    final updated = habit.copyWith(
      reminderEnabled: enabled,
      reminderTime: enabled
          ? (habit.reminderTime ?? DateTime(2026, 1, 1, 5, 0))
          : null,
    );
    try {
      await _repository.updateHabit(updated);
      state = state.copyWith(habit: updated);
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
    }
  }

  Future<void> setReminderTime(DateTime time) async {
    final habit = state.habit;
    if (habit == null) return;
    final updated = habit.copyWith(reminderTime: time);
    try {
      await _repository.updateHabit(updated);
      state = state.copyWith(habit: updated);
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
    }
  }
}

final habitDetailProvider =
    StateNotifierProvider.family<HabitDetailNotifier, HabitDetailState, String>(
      (ref, habitId) {
        ref.watch(dayRolloverProvider);
        final repo = ref.watch(habitRepositoryProvider);
        return HabitDetailNotifier(habitId, repo, ref);
      },
    );
