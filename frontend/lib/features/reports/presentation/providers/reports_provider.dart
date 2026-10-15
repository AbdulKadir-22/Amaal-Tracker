import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/di/providers.dart' show
    dayRolloverProvider,
    getCompletionTrendUseCaseProvider,
    getIbadahProgressUseCaseProvider,
    getReportSummaryUseCaseProvider,
    quranHomeNotifierProvider,
    reportsLocalDataSourceProvider,
    salahStateNotifierProvider,
    zikrStateNotifierProvider;
import '../../../habits/presentation/providers/habit_dashboard_provider.dart';
import '../../../home/presentation/providers/home_state_provider.dart';
import '../../data/datasources/reports_local_datasource.dart';
import '../../domain/models/completion_trend_point.dart';
import '../../domain/models/ibadah_progress.dart';
import '../../domain/models/report_date_range.dart';
import '../../domain/models/report_summary.dart';
import '../../domain/usecases/get_completion_trend_usecase.dart';
import '../../domain/usecases/get_ibadah_progress_usecase.dart';
import '../../domain/usecases/get_report_summary_usecase.dart';
import 'report_period_provider.dart';

/// Status of the Reports screen data state.
enum ReportsStatus {
  /// Initial or full fetch in progress with no prior data.
  loading,

  /// Data successfully loaded with tracked activity.
  data,

  /// Range has zero activity across all modules (no completed, missed, or pending activity).
  /// Note: A range with missed or pending items is considered [data] (even at 0%), not empty.
  empty,

  /// An error occurred while fetching reports data.
  error,
}

/// State of the Reports screen.
@immutable
class ReportsState {
  /// Current lifecycle / load status.
  final ReportsStatus status;

  /// Aggregated summary statistics for [range].
  final ReportSummary? summary;

  /// Progress breakdown across all 5 canonical ibadah types.
  final List<IbadahProgress> ibadahProgress;

  /// List of completion trend chart points.
  final List<CompletionTrendPoint> trend;

  /// The date range this data represents.
  final ReportDateRange? range;

  /// Error object if [status] == [ReportsStatus.error].
  final Object? error;

  /// Whether a background reload is in flight while previous data remains visible.
  final bool isRefreshing;

  const ReportsState({
    required this.status,
    this.summary,
    this.ibadahProgress = const [],
    this.trend = const [],
    this.range,
    this.error,
    this.isRefreshing = false,
  });

  /// Initial loading state for an optional [range].
  factory ReportsState.initial([ReportDateRange? range]) {
    return ReportsState(
      status: ReportsStatus.loading,
      range: range,
    );
  }

  ReportsState copyWith({
    ReportsStatus? status,
    ReportSummary? summary,
    List<IbadahProgress>? ibadahProgress,
    List<CompletionTrendPoint>? trend,
    ReportDateRange? range,
    Object? error,
    bool clearError = false,
    bool? isRefreshing,
  }) {
    return ReportsState(
      status: status ?? this.status,
      summary: summary ?? this.summary,
      ibadahProgress: ibadahProgress ?? this.ibadahProgress,
      trend: trend ?? this.trend,
      range: range ?? this.range,
      error: clearError ? null : (error ?? this.error),
      isRefreshing: isRefreshing ?? this.isRefreshing,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReportsState &&
          runtimeType == other.runtimeType &&
          status == other.status &&
          summary == other.summary &&
          listEquals(ibadahProgress, other.ibadahProgress) &&
          listEquals(trend, other.trend) &&
          range == other.range &&
          error == other.error &&
          isRefreshing == other.isRefreshing;

  @override
  int get hashCode =>
      status.hashCode ^
      summary.hashCode ^
      Object.hashAll(ibadahProgress) ^
      Object.hashAll(trend) ^
      range.hashCode ^
      error.hashCode ^
      isRefreshing.hashCode;
}

/// Controller managing reports loading, concurrency, debouncing, and cache invalidation.
class ReportsNotifier extends StateNotifier<ReportsState> {
  final GetReportSummaryUseCase _getSummaryUseCase;
  final GetIbadahProgressUseCase _getProgressUseCase;
  final GetCompletionTrendUseCase _getTrendUseCase;
  final ReportsLocalDataSource _localDataSource;
  final DateTime Function() _clock;

  /// Coalescing delay for burst data-change signals.
  static const Duration coalescingDelay = Duration(milliseconds: 350);

  /// Request token sequence counter to prevent race conditions.
  int _currentRequestId = 0;

  /// Debounce timer for coalescing external change signals.
  Timer? _debounceTimer;

  ReportsNotifier({
    required GetReportSummaryUseCase getSummaryUseCase,
    required GetIbadahProgressUseCase getProgressUseCase,
    required GetCompletionTrendUseCase getTrendUseCase,
    required ReportsLocalDataSource localDataSource,
    DateTime Function()? clock,
  })  : _getSummaryUseCase = getSummaryUseCase,
        _getProgressUseCase = getProgressUseCase,
        _getTrendUseCase = getTrendUseCase,
        _localDataSource = localDataSource,
        _clock = clock ?? DateTime.now,
        super(const ReportsState(status: ReportsStatus.loading));

  /// Loads reports data for [range].
  ///
  /// Concurrently fetches summary, progress, and trend.
  /// Guarantees race safety using request tokens: stale responses are discarded.
  Future<void> loadForRange(ReportDateRange range, {bool forceRefresh = false}) async {
    final requestId = ++_currentRequestId;

    if (forceRefresh) {
      _localDataSource.invalidateCache();
    }

    final hasExistingData = state.summary != null;
    if (hasExistingData) {
      state = state.copyWith(isRefreshing: true, clearError: true);
    } else {
      state = state.copyWith(status: ReportsStatus.loading, range: range, clearError: true);
    }

    try {
      final now = _clock();

      // Concurrently query use cases for the single range
      final results = await Future.wait([
        _getSummaryUseCase(range),
        _getProgressUseCase(range),
        _getTrendUseCase(range, today: now),
      ]);

      // Discard response if a newer request was dispatched while this was in-flight
      if (requestId != _currentRequestId || !mounted) {
        return;
      }

      final summary = results[0] as ReportSummary;
      final progress = results[1] as List<IbadahProgress>;
      final trend = results[2] as List<CompletionTrendPoint>;

      // Determine if range is truly empty:
      // hasData is false (total == 0) AND every progress item has 0 completed and 0 target
      final isProgressEmpty = progress.every((p) => p.completed == 0 && p.target == 0);
      final isEmpty = !summary.hasData && isProgressEmpty;

      state = ReportsState(
        status: isEmpty ? ReportsStatus.empty : ReportsStatus.data,
        summary: summary,
        ibadahProgress: progress,
        trend: trend,
        range: range,
        isRefreshing: false,
      );
    } catch (e) {
      if (requestId != _currentRequestId || !mounted) return;

      state = state.copyWith(
        status: hasExistingData ? state.status : ReportsStatus.error,
        error: e,
        isRefreshing: false,
      );
    }
  }

  /// Forces a reload of the currently active range, invalidating cache.
  Future<void> refresh() async {
    if (state.range != null) {
      await loadForRange(state.range!, forceRefresh: true);
    }
  }

  /// Retries loading after an error.
  Future<void> retry() async {
    if (state.range != null) {
      await loadForRange(state.range!);
    }
  }

  /// Signals that underlying module data has changed.
  ///
  /// If [currentRange] is current (contains today), debounces and triggers a refresh.
  /// Past ranges are unaffected.
  void notifyDataChanged(ReportDateRange currentRange) {
    final today = _clock();
    final isCurrent = currentRange.containsDate(today);

    if (!isCurrent) return;

    _debounceTimer?.cancel();
    _debounceTimer = Timer(coalescingDelay, () {
      if (!mounted) return;
      loadForRange(currentRange, forceRefresh: true);
    });
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    super.dispose();
  }
}

/// Flag controlling whether [reportsProvider] hooks into external feature providers.
/// Defaults to true in production. Tests can override this to false.
final reportsEnableListenersProvider = Provider<bool>((ref) => true);

/// Provider managing the main Reports dashboard state.
final reportsProvider =
    StateNotifierProvider<ReportsNotifier, ReportsState>((ref) {
  final summaryUseCase = ref.watch(getReportSummaryUseCaseProvider);
  final progressUseCase = ref.watch(getIbadahProgressUseCaseProvider);
  final trendUseCase = ref.watch(getCompletionTrendUseCaseProvider);
  final localDataSource = ref.watch(reportsLocalDataSourceProvider);
  final enableExternalListeners = ref.watch(reportsEnableListenersProvider);

  final notifier = ReportsNotifier(
    getSummaryUseCase: summaryUseCase,
    getProgressUseCase: progressUseCase,
    getTrendUseCase: trendUseCase,
    localDataSource: localDataSource,
    clock: () => ref.read(dayRolloverProvider),
  );

  // 1. Initial load & period change listener
  final periodState = ref.watch(reportPeriodProvider);
  notifier.loadForRange(periodState.range);

  ref.listen<ReportPeriodState>(reportPeriodProvider, (previous, next) {
    if (previous?.range != next.range) {
      notifier.loadForRange(next.range);
    }
  });

  // 2. Day rollover listener
  ref.listen<DateTime>(dayRolloverProvider, (previous, next) {
    if (previous != next) {
      final currentRange = ref.read(reportPeriodProvider).range;
      notifier.loadForRange(currentRange, forceRefresh: true);
    }
  });

  // 3. Reactive invalidation listeners on other feature providers
  if (enableExternalListeners) {
    // Salah logged prayer / status changes
    ref.listen(salahStateNotifierProvider, (previous, next) {
      notifier.notifyDataChanged(ref.read(reportPeriodProvider).range);
    });

    // Habits logged / changed
    ref.listen(habitDashboardProvider, (previous, next) {
      notifier.notifyDataChanged(ref.read(reportPeriodProvider).range);
    });

    // Zikr incremented / changed
    ref.listen(zikrStateNotifierProvider, (previous, next) {
      notifier.notifyDataChanged(ref.read(reportPeriodProvider).range);
    });

    // Quran session recorded / progress changed
    ref.listen(quranHomeNotifierProvider, (previous, next) {
      notifier.notifyDataChanged(ref.read(reportPeriodProvider).range);
    });

    // Home menstrual mode toggle
    ref.listen(homeStateProvider, (previous, current) {
      if (previous?.isMenstrualModeActive != current.isMenstrualModeActive) {
        notifier.notifyDataChanged(ref.read(reportPeriodProvider).range);
      }
    });
  }

  return notifier;
});
