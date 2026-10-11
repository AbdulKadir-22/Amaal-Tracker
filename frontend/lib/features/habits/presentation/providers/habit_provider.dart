import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/habit_local_datasource.dart';
import '../../data/repositories/habit_repository_impl.dart';
import '../../domain/entities/habit_entity.dart';
import '../../domain/repositories/habit_repository.dart';

final habitLocalDatasourceProvider = Provider<HabitLocalDatasource>((ref) {
  return HabitLocalDatasourceImpl();
});

final habitRepositoryProvider = Provider<HabitRepository>((ref) {
  final datasource = ref.watch(habitLocalDatasourceProvider);
  return HabitRepositoryImpl(datasource: datasource);
});

class HabitsListState {
  final List<HabitEntity> habits;
  final bool isLoading;
  final String? error;

  const HabitsListState({
    this.habits = const [],
    this.isLoading = false,
    this.error,
  });

  HabitsListState copyWith({
    List<HabitEntity>? habits,
    bool? isLoading,
    String? error,
  }) {
    return HabitsListState(
      habits: habits ?? this.habits,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class HabitsListNotifier extends StateNotifier<HabitsListState> {
  final HabitRepository _repository;

  HabitsListNotifier(this._repository) : super(const HabitsListState()) {
    loadHabits();
  }

  Future<void> loadHabits() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final habits = await _repository.getActiveHabits();
      state = state.copyWith(habits: habits, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> createHabit(HabitEntity habit) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _repository.createHabit(habit);
      await loadHabits();
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> updateHabit(HabitEntity habit) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _repository.updateHabit(habit);
      await loadHabits();
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> archiveHabit(String id) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _repository.archiveHabit(id);
      await loadHabits();
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> unarchiveHabit(String id) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _repository.unarchiveHabit(id);
      await loadHabits();
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> deleteHabit(String id) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _repository.deleteHabit(id);
      await loadHabits();
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }
}

final habitsListProvider =
    StateNotifierProvider<HabitsListNotifier, HabitsListState>((ref) {
  final repo = ref.watch(habitRepositoryProvider);
  return HabitsListNotifier(repo);
});

final habitDetailProvider =
    FutureProvider.family<HabitEntity?, String>((ref, id) async {
  final repo = ref.watch(habitRepositoryProvider);
  return repo.getHabitById(id);
});
