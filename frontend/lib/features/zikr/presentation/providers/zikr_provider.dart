import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/zikr_entity.dart';
import '../../domain/repositories/zikr_repository.dart';

class ZikrState {
  final List<ZikrEntity> allZikrs;
  final List<ZikrEntity> customZikrs;
  final List<ZikrEntity> defaultZikrs;
  final int todayTotal;
  final double dailyGoalPercentage;
  final int streakDays;
  final int allTimeTotal;
  final int dailyGoal;
  final bool isLoading;

  const ZikrState({
    this.allZikrs = const [],
    this.customZikrs = const [],
    this.defaultZikrs = const [],
    this.todayTotal = 0,
    this.dailyGoalPercentage = 0.0,
    this.streakDays = 0,
    this.allTimeTotal = 0,
    this.dailyGoal = 0,
    this.isLoading = false,
  });

  ZikrEntity? getZikrById(String id) {
    try {
      return allZikrs.firstWhere((z) => z.id == id);
    } catch (_) {
      return null;
    }
  }

  ZikrState copyWith({
    List<ZikrEntity>? allZikrs,
    List<ZikrEntity>? customZikrs,
    List<ZikrEntity>? defaultZikrs,
    int? todayTotal,
    double? dailyGoalPercentage,
    int? streakDays,
    int? allTimeTotal,
    int? dailyGoal,
    bool? isLoading,
  }) {
    return ZikrState(
      allZikrs: allZikrs ?? this.allZikrs,
      customZikrs: customZikrs ?? this.customZikrs,
      defaultZikrs: defaultZikrs ?? this.defaultZikrs,
      todayTotal: todayTotal ?? this.todayTotal,
      dailyGoalPercentage: dailyGoalPercentage ?? this.dailyGoalPercentage,
      streakDays: streakDays ?? this.streakDays,
      allTimeTotal: allTimeTotal ?? this.allTimeTotal,
      dailyGoal: dailyGoal ?? this.dailyGoal,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class ZikrNotifier extends StateNotifier<ZikrState> {
  final ZikrRepository _repository;

  ZikrNotifier(this._repository) : super(const ZikrState()) {
    loadZikrs();
  }

  Future<void> loadZikrs() async {
    state = state.copyWith(isLoading: true);
    try {
      final all = await _repository.getAllZikrs();
      final custom = await _repository.getCustomZikrs();
      final defaultList = await _repository.getDefaultZikrs();
      final todayTotal = await _repository.getTodayTotalDhikr();
      final goalPct = await _repository.getDailyGoalPercentage();
      final streak = await _repository.getStreakDays();
      final allTime = await _repository.getAllTimeTotalDhikr();
      final goal = await _repository.getDailyGoal();

      state = state.copyWith(
        allZikrs: all,
        customZikrs: custom,
        defaultZikrs: defaultList,
        todayTotal: todayTotal,
        dailyGoalPercentage: goalPct,
        streakDays: streak,
        allTimeTotal: allTime,
        dailyGoal: goal,
        isLoading: false,
      );
    } catch (_) {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> onDayRollover() async {
    await loadZikrs();
  }

  Future<void> addCustomZikr(ZikrEntity zikr) async {
    await _repository.addCustomZikr(zikr);
    await loadZikrs();
  }

  Future<void> incrementCount(String id) async {
    await _repository.incrementCount(id);
    await loadZikrs();
  }

  Future<void> undoLastIncrement(String id) async {
    await _repository.undoLastIncrement(id);
    await loadZikrs();
  }

  Future<void> resetCount(String id) async {
    await _repository.resetCount(id);
    await loadZikrs();
  }

  Future<void> setCount(String id, int count) async {
    await _repository.setCount(id, count);
    await loadZikrs();
  }

  Future<void> updateTarget(String id, int newTarget) async {
    await _repository.updateTarget(id, newTarget);
    await loadZikrs();
  }

  Future<void> deleteCustomZikr(String id) async {
    await _repository.deleteCustomZikr(id);
    await loadZikrs();
  }
}
