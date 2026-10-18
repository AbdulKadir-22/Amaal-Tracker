import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/di/providers.dart' show
    dayRolloverProvider,
    quranHomeNotifierProvider,
    salahStateNotifierProvider,
    zikrStateNotifierProvider,
    reportsRepositoryProvider,
    calculateOverallStreakUseCaseProvider;
import '../../../habits/presentation/providers/habit_dashboard_provider.dart';
import '../../domain/models/achievements_data.dart';
import '../../domain/models/badge_category.dart';
import '../../domain/usecases/get_achievements_usecase.dart';

/// Status of the Achievements screen data state.
enum AchievementsStatus {
  loading,
  data,
  empty,
  error,
}

@immutable
class AchievementsState {
  final AchievementsStatus status;
  final AchievementsData data;
  final bool isRefreshing;
  final Object? error;

  const AchievementsState({
    required this.status,
    this.data = const AchievementsData(),
    this.isRefreshing = false,
    this.error,
  });

  factory AchievementsState.initial() => const AchievementsState(
        status: AchievementsStatus.loading,
      );

  AchievementsState copyWith({
    AchievementsStatus? status,
    AchievementsData? data,
    bool? isRefreshing,
    Object? error,
  }) {
    return AchievementsState(
      status: status ?? this.status,
      data: data ?? this.data,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      error: error ?? this.error,
    );
  }
}

class AchievementsNotifier extends StateNotifier<AchievementsState> {
  final GetAchievementsUseCase _getAchievementsUseCase;
  final Ref _ref;

  Timer? _coalesceTimer;
  int _requestToken = 0;

  AchievementsNotifier({
    required GetAchievementsUseCase getAchievementsUseCase,
    required Ref ref,
  })  : _getAchievementsUseCase = getAchievementsUseCase,
        _ref = ref,
        super(AchievementsState.initial()) {
    _initChangeListeners();
    load();
  }

  void _initChangeListeners() {
    _ref.listen(salahStateNotifierProvider, (previous, next) => _scheduleCoalescedReload());
    _ref.listen(zikrStateNotifierProvider, (previous, next) => _scheduleCoalescedReload());
    _ref.listen(quranHomeNotifierProvider, (previous, next) => _scheduleCoalescedReload());
    _ref.listen(habitDashboardProvider, (previous, next) => _scheduleCoalescedReload());
    _ref.listen(dayRolloverProvider, (previous, next) => _scheduleCoalescedReload());
  }

  void _scheduleCoalescedReload() {
    _coalesceTimer?.cancel();
    _coalesceTimer = Timer(const Duration(milliseconds: 300), () {
      if (mounted) {
        refresh();
      }
    });
  }

  Future<void> load() async {
    final token = ++_requestToken;
    state = state.copyWith(status: AchievementsStatus.loading);

    try {
      final data = await _getAchievementsUseCase(
        selectedCategory: state.data.selectedCategory,
      );

      if (token != _requestToken || !mounted) return;

      state = state.copyWith(
        status: AchievementsStatus.data,
        data: data,
        isRefreshing: false,
      );
    } catch (e) {
      if (token != _requestToken || !mounted) return;
      state = state.copyWith(
        status: AchievementsStatus.error,
        error: e,
        isRefreshing: false,
      );
    }
  }

  Future<void> refresh() async {
    final token = ++_requestToken;
    state = state.copyWith(isRefreshing: true);

    try {
      final data = await _getAchievementsUseCase(
        selectedCategory: state.data.selectedCategory,
      );

      if (token != _requestToken || !mounted) return;

      state = state.copyWith(
        status: AchievementsStatus.data,
        data: data,
        isRefreshing: false,
      );
    } catch (e) {
      if (token != _requestToken || !mounted) return;
      state = state.copyWith(isRefreshing: false);
    }
  }

  void setCategory(BadgeCategory category) {
    if (state.data.selectedCategory == category) return;
    state = state.copyWith(
      data: state.data.copyWith(selectedCategory: category),
    );
  }

  @override
  void dispose() {
    _coalesceTimer?.cancel();
    super.dispose();
  }
}

final getAchievementsUseCaseProvider = Provider<GetAchievementsUseCase>((ref) {
  return GetAchievementsUseCase(
    repository: ref.watch(reportsRepositoryProvider),
    calculateStreakUseCase: ref.watch(calculateOverallStreakUseCaseProvider),
  );
});

final achievementsProvider =
    StateNotifierProvider<AchievementsNotifier, AchievementsState>((ref) {
  final useCase = ref.watch(getAchievementsUseCaseProvider);
  return AchievementsNotifier(
    getAchievementsUseCase: useCase,
    ref: ref,
  );
});
