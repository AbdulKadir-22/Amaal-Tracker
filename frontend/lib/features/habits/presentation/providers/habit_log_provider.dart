import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../../app/di/providers.dart' show dayRolloverProvider;
import '../../domain/entities/habit_log_entity.dart';
import '../../domain/enums/habit_log_status.dart';
import '../../domain/repositories/habit_repository.dart';
import 'habit_provider.dart';

final habitLogsProvider = FutureProvider.family<List<HabitLogEntity>, String>((
  ref,
  habitId,
) async {
  final repo = ref.watch(habitRepositoryProvider);
  return repo.getLogsForHabit(habitId);
});

class TodayHabitLogsState {
  final List<HabitLogEntity> logs;
  final bool isLoading;
  final String? error;

  const TodayHabitLogsState({
    this.logs = const [],
    this.isLoading = false,
    this.error,
  });

  HabitLogEntity? getLogForHabit(String habitId) {
    try {
      return logs.firstWhere((l) => l.habitId == habitId);
    } catch (_) {
      return null;
    }
  }

  TodayHabitLogsState copyWith({
    List<HabitLogEntity>? logs,
    bool? isLoading,
    String? error,
  }) {
    return TodayHabitLogsState(
      logs: logs ?? this.logs,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class TodayHabitLogsNotifier extends StateNotifier<TodayHabitLogsState> {
  final HabitRepository _repository;

  TodayHabitLogsNotifier(this._repository)
    : super(const TodayHabitLogsState()) {
    loadTodayLogs();
  }

  Future<void> loadTodayLogs() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final logs = await _repository.getLogsForDateRange(today, today);
      state = state.copyWith(logs: logs, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> logHabit({
    required String habitId,
    required HabitLogStatus status,
    DateTime? date,
  }) async {
    try {
      final targetDate = date ?? DateTime.now();
      final normalisedDate = DateTime(
        targetDate.year,
        targetDate.month,
        targetDate.day,
      );
      final existing = await _repository.getLogForHabitAndDate(
        habitId,
        normalisedDate,
      );
      final log = HabitLogEntity(
        id: existing?.id ?? const Uuid().v4(),
        habitId: habitId,
        date: normalisedDate,
        status: status,
        timestamp: DateTime.now(),
      );
      await _repository.logHabit(log);
      await loadTodayLogs();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }
}

final todayHabitLogsProvider =
    StateNotifierProvider<TodayHabitLogsNotifier, TodayHabitLogsState>((ref) {
      // Re-evaluate when day changes
      ref.watch(dayRolloverProvider);
      final repo = ref.watch(habitRepositoryProvider);
      return TodayHabitLogsNotifier(repo);
    });

final logHabitProvider =
    Provider<
      Future<void> Function({
        required String habitId,
        required HabitLogStatus status,
        DateTime? date,
      })
    >((ref) {
      final repo = ref.watch(habitRepositoryProvider);
      return ({
        required String habitId,
        required HabitLogStatus status,
        DateTime? date,
      }) async {
        final targetDate = date ?? DateTime.now();
        final normalisedDate = DateTime(
          targetDate.year,
          targetDate.month,
          targetDate.day,
        );
        final existing = await repo.getLogForHabitAndDate(
          habitId,
          normalisedDate,
        );
        final log = HabitLogEntity(
          id: existing?.id ?? const Uuid().v4(),
          habitId: habitId,
          date: normalisedDate,
          status: status,
          timestamp: DateTime.now(),
        );
        await repo.logHabit(log);
        ref.read(todayHabitLogsProvider.notifier).loadTodayLogs();
        ref.invalidate(habitLogsProvider(habitId));
      };
    });
