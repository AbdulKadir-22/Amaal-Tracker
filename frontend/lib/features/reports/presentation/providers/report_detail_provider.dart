import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/di/providers.dart' show
    getDailyCompletionStatsUseCaseProvider,
    getIbadahProgressUseCaseProvider;
import '../../domain/models/daily_completion_stats.dart';
import '../../domain/models/ibadah_progress.dart';
import '../../domain/models/report_date_range.dart';
import '../../domain/usecases/get_daily_completion_stats_usecase.dart';
import '../../domain/usecases/get_ibadah_progress_usecase.dart';
import 'report_period_provider.dart';

/// Single-day completion data point for an [IbadahType] series.
@immutable
class IbadahDailyPoint {
  final DateTime date;
  final int completed;
  final int target;
  final double percent;

  const IbadahDailyPoint({
    required this.date,
    required this.completed,
    required this.target,
    required this.percent,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is IbadahDailyPoint &&
          runtimeType == other.runtimeType &&
          date == other.date &&
          completed == other.completed &&
          target == other.target &&
          percent == other.percent;

  @override
  int get hashCode =>
      date.hashCode ^ completed.hashCode ^ target.hashCode ^ percent.hashCode;
}

/// Status of the Report Detail data state.
enum ReportDetailStatus {
  loading,
  data,
  empty,
  error,
}

/// State for the Report Detail screen for a specific [IbadahType].
@immutable
class ReportDetailState {
  final IbadahType type;
  final ReportDateRange? range;
  final IbadahProgress? progress;
  final List<DailyCompletionStats> dailyStats;
  final List<IbadahDailyPoint> series;
  final ReportDetailStatus status;
  final Object? error;
  final bool isRefreshing;

  const ReportDetailState({
    required this.type,
    this.range,
    this.progress,
    this.dailyStats = const [],
    this.series = const [],
    required this.status,
    this.error,
    this.isRefreshing = false,
  });

  factory ReportDetailState.initial(IbadahType type) {
    return ReportDetailState(
      type: type,
      status: ReportDetailStatus.loading,
    );
  }

  ReportDetailState copyWith({
    IbadahType? type,
    ReportDateRange? range,
    IbadahProgress? progress,
    List<DailyCompletionStats>? dailyStats,
    List<IbadahDailyPoint>? series,
    ReportDetailStatus? status,
    Object? error,
    bool clearError = false,
    bool? isRefreshing,
  }) {
    return ReportDetailState(
      type: type ?? this.type,
      range: range ?? this.range,
      progress: progress ?? this.progress,
      dailyStats: dailyStats ?? this.dailyStats,
      series: series ?? this.series,
      status: status ?? this.status,
      error: clearError ? null : (error ?? this.error),
      isRefreshing: isRefreshing ?? this.isRefreshing,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReportDetailState &&
          runtimeType == other.runtimeType &&
          type == other.type &&
          range == other.range &&
          progress == other.progress &&
          listEquals(dailyStats, other.dailyStats) &&
          listEquals(series, other.series) &&
          status == other.status &&
          error == other.error &&
          isRefreshing == other.isRefreshing;

  @override
  int get hashCode =>
      type.hashCode ^
      range.hashCode ^
      progress.hashCode ^
      Object.hashAll(dailyStats) ^
      Object.hashAll(series) ^
      status.hashCode ^
      error.hashCode ^
      isRefreshing.hashCode;
}

/// Controller managing Report Detail state for a specific [IbadahType].
class ReportDetailNotifier extends StateNotifier<ReportDetailState> {
  final IbadahType type;
  final GetDailyCompletionStatsUseCase _getDailyStatsUseCase;
  final GetIbadahProgressUseCase _getProgressUseCase;

  int _currentRequestId = 0;

  ReportDetailNotifier({
    required this.type,
    required GetDailyCompletionStatsUseCase getDailyStatsUseCase,
    required GetIbadahProgressUseCase getProgressUseCase,
  })  : _getDailyStatsUseCase = getDailyStatsUseCase,
        _getProgressUseCase = getProgressUseCase,
        super(ReportDetailState.initial(type));

  /// Loads detail data for [range].
  Future<void> loadForRange(ReportDateRange range) async {
    final requestId = ++_currentRequestId;

    final hasData = state.progress != null;
    if (hasData) {
      state = state.copyWith(isRefreshing: true, clearError: true);
    } else {
      state = state.copyWith(status: ReportDetailStatus.loading, range: range, clearError: true);
    }

    try {
      final results = await Future.wait([
        _getDailyStatsUseCase(range),
        _getProgressUseCase(range),
      ]);

      if (requestId != _currentRequestId || !mounted) return;

      final allDailyStats = results[0] as List<DailyCompletionStats>;
      final allProgress = results[1] as List<IbadahProgress>;

      // Find progress item for this type
      final itemProgress = allProgress.firstWhere(
        (p) => p.type == type,
        orElse: () => IbadahProgress(
          type: type,
          completed: 0,
          target: 0,
          unit: IbadahUnit.count,
        ),
      );

      // Build daily series from DailyCompletionStats.byType
      final series = <IbadahDailyPoint>[];
      for (final day in allDailyStats) {
        final typeProgress = day.byType[type];
        if (typeProgress != null) {
          series.add(
            IbadahDailyPoint(
              date: day.date,
              completed: typeProgress.completed,
              target: typeProgress.target,
              percent: typeProgress.percent,
            ),
          );
        } else {
          series.add(
            IbadahDailyPoint(
              date: day.date,
              completed: 0,
              target: 0,
              percent: 0.0,
            ),
          );
        }
      }

      // Check if empty (e.g. Duas without history or zero activity & target)
      final isEmpty = itemProgress.completed == 0 && itemProgress.target == 0;

      state = ReportDetailState(
        type: type,
        range: range,
        progress: itemProgress,
        dailyStats: allDailyStats,
        series: series,
        status: isEmpty ? ReportDetailStatus.empty : ReportDetailStatus.data,
        isRefreshing: false,
      );
    } catch (e) {
      if (requestId != _currentRequestId || !mounted) return;

      state = state.copyWith(
        status: hasData ? state.status : ReportDetailStatus.error,
        error: e,
        isRefreshing: false,
      );
    }
  }

  /// Retries loading data.
  Future<void> retry() async {
    if (state.range != null) {
      await loadForRange(state.range!);
    }
  }
}

/// Provider family providing report detail state keyed by [IbadahType].
///
/// Automatically stays synchronized with the shared [reportPeriodProvider].
final reportDetailProvider = StateNotifierProvider.family<
    ReportDetailNotifier, ReportDetailState, IbadahType>((ref, type) {
  final dailyStatsUseCase = ref.watch(getDailyCompletionStatsUseCaseProvider);
  final progressUseCase = ref.watch(getIbadahProgressUseCaseProvider);

  final notifier = ReportDetailNotifier(
    type: type,
    getDailyStatsUseCase: dailyStatsUseCase,
    getProgressUseCase: progressUseCase,
  );

  // Read current shared period range and load
  final periodState = ref.watch(reportPeriodProvider);
  notifier.loadForRange(periodState.range);

  // Listen to shared period range changes
  ref.listen<ReportPeriodState>(reportPeriodProvider, (previous, next) {
    if (previous?.range != next.range) {
      notifier.loadForRange(next.range);
    }
  });

  return notifier;
});
