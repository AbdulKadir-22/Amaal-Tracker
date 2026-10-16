import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/di/providers.dart' show
    dayRolloverProvider,
    getOverallProgressSummaryUseCaseProvider,
    quranHomeNotifierProvider,
    reportsClockProvider,
    salahStateNotifierProvider,
    zikrStateNotifierProvider;
import '../../../habits/presentation/providers/habit_dashboard_provider.dart';
import '../../domain/models/overall_progress_summary.dart';

@immutable
class OverviewState {
  final OverallProgressSummary? summary;
  final bool isLoading;
  final String? errorMessage;

  const OverviewState({
    this.summary,
    this.isLoading = true,
    this.errorMessage,
  });

  OverviewState copyWith({
    OverallProgressSummary? summary,
    bool? isLoading,
    String? errorMessage,
  }) {
    return OverviewState(
      summary: summary ?? this.summary,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }
}

class OverviewNotifier extends StateNotifier<OverviewState> {
  final Ref _ref;
  int _requestToken = 0;
  Timer? _coalesceTimer;

  OverviewNotifier(this._ref) : super(const OverviewState()) {
    _initSignals();
    load();
  }

  void _initSignals() {
    _ref.listen(salahStateNotifierProvider, (previous, next) => _coalescedRefresh());
    _ref.listen(zikrStateNotifierProvider, (previous, next) => _coalescedRefresh());
    _ref.listen(quranHomeNotifierProvider, (previous, next) => _coalescedRefresh());
    _ref.listen(habitDashboardProvider, (previous, next) => _coalescedRefresh());
    _ref.listen(dayRolloverProvider, (previous, next) => _coalescedRefresh());
  }

  void _coalescedRefresh() {
    _coalesceTimer?.cancel();
    _coalesceTimer = Timer(const Duration(milliseconds: 300), () {
      if (mounted) {
        load();
      }
    });
  }

  Future<void> load() async {
    final token = ++_requestToken;
    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      final getSummaryUseCase = _ref.read(getOverallProgressSummaryUseCaseProvider);
      final clock = _ref.read(reportsClockProvider);

      final summary = await getSummaryUseCase(referenceDate: clock());

      if (token == _requestToken && mounted) {
        state = state.copyWith(
          summary: summary,
          isLoading: false,
          errorMessage: null,
        );
      }
    } catch (e) {
      if (token == _requestToken && mounted) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: e.toString(),
        );
      }
    }
  }

  Future<void> refresh() => load();

  @override
  void dispose() {
    _coalesceTimer?.cancel();
    super.dispose();
  }
}

final overviewProvider =
    StateNotifierProvider<OverviewNotifier, OverviewState>((ref) {
  return OverviewNotifier(ref);
});
