import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/di/providers.dart' show dayRolloverProvider;
import '../../domain/entities/habit_entity.dart';
import '../../domain/entities/habit_log_entity.dart';
import '../../domain/models/habit_heatmap_level.dart';
import '../../domain/models/habit_insight.dart';
import '../../domain/models/streak_stats.dart';
import '../../domain/repositories/habit_repository.dart';
import '../../domain/usecases/calculate_heatmap_data_usecase.dart';
import '../../domain/usecases/calculate_streak_stats_usecase.dart';
import '../../domain/usecases/generate_habit_insights_usecase.dart';
import 'habit_provider.dart';

class HabitStreakState {
  final HabitEntity? habit;
  final StreakStats stats;
  final List<HabitInsight> insights;
  final Map<DateTime, HabitHeatmapLevel> heatmapData;
  final DateTime selectedMonth;
  final bool isLoading;
  final String? errorMessage;

  const HabitStreakState({
    this.habit,
    this.stats = const StreakStats(),
    this.insights = const [],
    this.heatmapData = const {},
    required this.selectedMonth,
    this.isLoading = false,
    this.errorMessage,
  });

  HabitStreakState copyWith({
    HabitEntity? habit,
    StreakStats? stats,
    List<HabitInsight>? insights,
    Map<DateTime, HabitHeatmapLevel>? heatmapData,
    DateTime? selectedMonth,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return HabitStreakState(
      habit: habit ?? this.habit,
      stats: stats ?? this.stats,
      insights: insights ?? this.insights,
      heatmapData: heatmapData ?? this.heatmapData,
      selectedMonth: selectedMonth ?? this.selectedMonth,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class HabitStreakNotifier extends StateNotifier<HabitStreakState> {
  final String? habitId;
  final HabitRepository _repository;
  final CalculateStreakStatsUsecase _streakStatsUsecase;
  final GenerateHabitInsightsUsecase _insightsUsecase;
  final CalculateHeatmapDataUsecase _heatmapUsecase;

  List<HabitEntity> _cachedHabits = [];
  List<HabitLogEntity> _cachedLogs = [];

  HabitStreakNotifier(
    this.habitId,
    this._repository, {
    CalculateStreakStatsUsecase streakStatsUsecase =
        const CalculateStreakStatsUsecase(),
    GenerateHabitInsightsUsecase insightsUsecase =
        const GenerateHabitInsightsUsecase(),
    CalculateHeatmapDataUsecase heatmapUsecase =
        const CalculateHeatmapDataUsecase(),
  }) : _streakStatsUsecase = streakStatsUsecase,
       _insightsUsecase = insightsUsecase,
       _heatmapUsecase = heatmapUsecase,
       super(
         HabitStreakState(
           selectedMonth: DateTime(
             DateTime.now().year,
             DateTime.now().month,
             1,
           ),
         ),
       ) {
    load();
  }

  Future<void> load() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final rangeStart = today.subtract(const Duration(days: 180));

      HabitEntity? scopedHabit;
      List<HabitEntity> habitsToAnalyze;

      if (habitId != null) {
        scopedHabit = await _repository.getHabitById(habitId!);
        habitsToAnalyze = scopedHabit != null ? [scopedHabit] : [];
      } else {
        habitsToAnalyze = await _repository.getActiveHabits();
      }

      final logs = await _repository.getLogsForDateRange(rangeStart, today);
      _cachedHabits = habitsToAnalyze;
      _cachedLogs = logs;

      _computeState(scopedHabit: scopedHabit, targetMonth: state.selectedMonth);
    } catch (e) {
      if (!mounted) return;
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  void _computeState({
    HabitEntity? scopedHabit,
    required DateTime targetMonth,
  }) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final stats = _streakStatsUsecase(
      habits: _cachedHabits,
      logs: _cachedLogs,
      referenceDate: today,
    );

    final insights = _insightsUsecase(
      habits: _cachedHabits,
      logs: _cachedLogs,
      referenceDate: today,
      isSingleHabit: habitId != null,
    );

    final monthStart = DateTime(targetMonth.year, targetMonth.month, 1);
    final daysInMonth = DateTime(
      targetMonth.year,
      targetMonth.month + 1,
      0,
    ).day;
    final monthEnd = DateTime(targetMonth.year, targetMonth.month, daysInMonth);

    final heatmapData = _heatmapUsecase(
      habits: _cachedHabits,
      logs: _cachedLogs,
      monthStart: monthStart,
      monthEnd: monthEnd,
      referenceDate: today,
      isSingleHabit: habitId != null,
    );

    if (!mounted) return;
    state = state.copyWith(
      habit: scopedHabit ?? state.habit,
      stats: stats,
      insights: insights,
      heatmapData: heatmapData,
      selectedMonth: monthStart,
      isLoading: false,
    );
  }

  void selectMonth(DateTime month) {
    final now = DateTime.now();
    final currentMonth = DateTime(now.year, now.month, 1);
    final targetMonth = DateTime(month.year, month.month, 1);

    // Block future months
    if (targetMonth.isAfter(currentMonth)) return;

    _computeState(scopedHabit: state.habit, targetMonth: targetMonth);
  }

  void previousMonth() {
    final prev = DateTime(
      state.selectedMonth.year,
      state.selectedMonth.month - 1,
      1,
    );
    selectMonth(prev);
  }

  void nextMonth() {
    final next = DateTime(
      state.selectedMonth.year,
      state.selectedMonth.month + 1,
      1,
    );
    selectMonth(next);
  }

  Future<void> refresh() async {
    await load();
  }
}

final habitStreakProvider =
    StateNotifierProvider.family<
      HabitStreakNotifier,
      HabitStreakState,
      String?
    >((ref, habitId) {
      ref.watch(dayRolloverProvider);
      final repo = ref.watch(habitRepositoryProvider);
      return HabitStreakNotifier(habitId, repo);
    });
