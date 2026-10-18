import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/di/providers.dart' show
    dayRolloverProvider,
    getDhikrProgressSummaryUseCaseProvider,
    getQuranProgressSummaryUseCaseProvider,
    quranHomeNotifierProvider,
    readingGoalNotifierProvider,
    readingProgressNotifierProvider,
    reportsClockProvider,
    zikrStateNotifierProvider;
import '../../domain/models/dhikr_progress_summary.dart';
import '../../domain/models/quran_progress_summary.dart';
import '../../domain/models/report_period.dart';
import '../../domain/usecases/get_dhikr_progress_summary_usecase.dart';
import '../../domain/usecases/get_quran_progress_summary_usecase.dart';
import 'reports_provider.dart' show reportsEnableListenersProvider;

/// The active dashboard mode on the Quran & Dhikr screen.
enum QuranDhikrMode {
  quran,
  dhikr,
}

/// Available sub-period filters for the Quran progress card.
enum QuranSubPeriod {
  thisWeek,
  thisMonth,
  thisYear;

  ReportPeriod toReportPeriod() {
    switch (this) {
      case QuranSubPeriod.thisWeek:
        return ReportPeriod.weekly;
      case QuranSubPeriod.thisMonth:
        return ReportPeriod.monthly;
      case QuranSubPeriod.thisYear:
        return ReportPeriod.yearly;
    }
  }
}

/// Available sub-period filters for the Dhikr progress card.
enum DhikrSubPeriod {
  today,
  thisWeek,
  thisMonth;

  ReportPeriod toReportPeriod() {
    switch (this) {
      case DhikrSubPeriod.today:
        return ReportPeriod.daily;
      case DhikrSubPeriod.thisWeek:
        return ReportPeriod.weekly;
      case DhikrSubPeriod.thisMonth:
        return ReportPeriod.monthly;
    }
  }
}

/// Lifecycle status for Quran & Dhikr data.
enum QuranDhikrStatus {
  loading,
  data,
  empty,
  error,
}

/// State representation of the Quran & Dhikr screen.
@immutable
class QuranDhikrState {
  final QuranDhikrStatus status;
  final QuranDhikrMode mode;
  final QuranSubPeriod quranPeriod;
  final DhikrSubPeriod dhikrPeriod;
  final QuranProgressSummary? quranSummary;
  final DhikrProgressSummary? dhikrSummary;
  final Object? error;
  final bool isRefreshing;

  const QuranDhikrState({
    required this.status,
    this.mode = QuranDhikrMode.quran,
    this.quranPeriod = QuranSubPeriod.thisMonth,
    this.dhikrPeriod = DhikrSubPeriod.thisWeek,
    this.quranSummary,
    this.dhikrSummary,
    this.error,
    this.isRefreshing = false,
  });

  factory QuranDhikrState.initial() {
    return const QuranDhikrState(status: QuranDhikrStatus.loading);
  }

  QuranDhikrState copyWith({
    QuranDhikrStatus? status,
    QuranDhikrMode? mode,
    QuranSubPeriod? quranPeriod,
    DhikrSubPeriod? dhikrPeriod,
    QuranProgressSummary? quranSummary,
    DhikrProgressSummary? dhikrSummary,
    Object? error,
    bool clearError = false,
    bool? isRefreshing,
  }) {
    return QuranDhikrState(
      status: status ?? this.status,
      mode: mode ?? this.mode,
      quranPeriod: quranPeriod ?? this.quranPeriod,
      dhikrPeriod: dhikrPeriod ?? this.dhikrPeriod,
      quranSummary: quranSummary ?? this.quranSummary,
      dhikrSummary: dhikrSummary ?? this.dhikrSummary,
      error: clearError ? null : (error ?? this.error),
      isRefreshing: isRefreshing ?? this.isRefreshing,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is QuranDhikrState &&
          runtimeType == other.runtimeType &&
          status == other.status &&
          mode == other.mode &&
          quranPeriod == other.quranPeriod &&
          dhikrPeriod == other.dhikrPeriod &&
          quranSummary == other.quranSummary &&
          dhikrSummary == other.dhikrSummary &&
          error == other.error &&
          isRefreshing == other.isRefreshing;

  @override
  int get hashCode =>
      status.hashCode ^
      mode.hashCode ^
      quranPeriod.hashCode ^
      dhikrPeriod.hashCode ^
      quranSummary.hashCode ^
      dhikrSummary.hashCode ^
      error.hashCode ^
      isRefreshing.hashCode;
}

/// State notifier managing Quran & Dhikr dashboard operations, mode switching,
/// independent sub-period updates, and race-safe concurrency.
class QuranDhikrNotifier extends StateNotifier<QuranDhikrState> {
  final GetQuranProgressSummaryUseCase _getQuranSummaryUseCase;
  final GetDhikrProgressSummaryUseCase _getDhikrSummaryUseCase;
  final DateTime Function() _clock;

  int _quranRequestId = 0;
  int _dhikrRequestId = 0;
  Timer? _debounceTimer;

  static const Duration coalescingDelay = Duration(milliseconds: 350);

  QuranDhikrNotifier({
    required GetQuranProgressSummaryUseCase getQuranSummaryUseCase,
    required GetDhikrProgressSummaryUseCase getDhikrSummaryUseCase,
    DateTime Function()? clock,
  })  : _getQuranSummaryUseCase = getQuranSummaryUseCase,
        _getDhikrSummaryUseCase = getDhikrSummaryUseCase,
        _clock = clock ?? DateTime.now,
        super(QuranDhikrState.initial()) {
    loadAll();
  }

  /// Switch the active dashboard mode (Quran or Dhikr).
  void setMode(QuranDhikrMode mode) {
    if (state.mode == mode) return;
    state = state.copyWith(mode: mode);
  }

  /// Switch the Quran sub-period and reload only the Quran summary.
  Future<void> setQuranPeriod(QuranSubPeriod period) async {
    if (state.quranPeriod == period && state.quranSummary != null) return;
    state = state.copyWith(quranPeriod: period);
    await _loadQuranOnly(period);
  }

  /// Switch the Dhikr sub-period and reload only the Dhikr summary.
  Future<void> setDhikrPeriod(DhikrSubPeriod period) async {
    if (state.dhikrPeriod == period && state.dhikrSummary != null) return;
    state = state.copyWith(dhikrPeriod: period);
    await _loadDhikrOnly(period);
  }

  /// Load both summaries concurrently (used initially, on refresh, and on day rollover).
  Future<void> loadAll({bool forceRefresh = false}) async {
    final quranId = ++_quranRequestId;
    final dhikrId = ++_dhikrRequestId;

    final hasExistingData = state.quranSummary != null || state.dhikrSummary != null;
    if (hasExistingData) {
      state = state.copyWith(isRefreshing: true, clearError: true);
    } else {
      state = state.copyWith(status: QuranDhikrStatus.loading, clearError: true);
    }

    try {
      final now = _clock();

      final results = await Future.wait([
        _getQuranSummaryUseCase(
          period: state.quranPeriod.toReportPeriod(),
          referenceDate: now,
        ),
        _getDhikrSummaryUseCase(
          period: state.dhikrPeriod.toReportPeriod(),
          referenceDate: now,
        ),
      ]);

      if (!mounted) return;
      final isQuranCurrent = (quranId == _quranRequestId);
      final isDhikrCurrent = (dhikrId == _dhikrRequestId);
      if (!isQuranCurrent && !isDhikrCurrent) return;

      final qSummary = isQuranCurrent ? (results[0] as QuranProgressSummary) : state.quranSummary;
      final dSummary = isDhikrCurrent ? (results[1] as DhikrProgressSummary) : state.dhikrSummary;

      final qRead = qSummary?.pagesRead ?? 0;
      final qToday = qSummary?.pagesToday ?? 0;
      final qStreak = qSummary?.currentStreak ?? 0;
      final dPeriod = dSummary?.countInPeriod ?? 0;
      final dToday = dSummary?.todayCount ?? 0;
      final dTotal = dSummary?.totalCount ?? 0;

      final isEmpty = qRead == 0 &&
          qToday == 0 &&
          qStreak == 0 &&
          dPeriod == 0 &&
          dToday == 0 &&
          dTotal == 0;

      state = state.copyWith(
        status: isEmpty ? QuranDhikrStatus.empty : QuranDhikrStatus.data,
        quranSummary: qSummary,
        dhikrSummary: dSummary,
        isRefreshing: false,
        clearError: true,
      );
    } catch (e) {
      if (!mounted) return;
      state = state.copyWith(
        status: hasExistingData ? state.status : QuranDhikrStatus.error,
        error: e,
        isRefreshing: false,
      );
    }
  }

  /// Reload only the Quran summary for the given [period].
  Future<void> _loadQuranOnly(QuranSubPeriod period) async {
    final requestId = ++_quranRequestId;
    state = state.copyWith(isRefreshing: true, clearError: true);

    try {
      final now = _clock();
      final summary = await _getQuranSummaryUseCase(
        period: period.toReportPeriod(),
        referenceDate: now,
      );

      if (!mounted || requestId != _quranRequestId) return;

      state = state.copyWith(
        status: QuranDhikrStatus.data,
        quranSummary: summary,
        isRefreshing: false,
        clearError: true,
      );
    } catch (e) {
      if (!mounted || requestId != _quranRequestId) return;
      state = state.copyWith(
        error: e,
        isRefreshing: false,
      );
    }
  }

  /// Reload only the Dhikr summary for the given [period].
  Future<void> _loadDhikrOnly(DhikrSubPeriod period) async {
    final requestId = ++_dhikrRequestId;
    state = state.copyWith(isRefreshing: true, clearError: true);

    try {
      final now = _clock();
      final summary = await _getDhikrSummaryUseCase(
        period: period.toReportPeriod(),
        referenceDate: now,
      );

      if (!mounted || requestId != _dhikrRequestId) return;

      state = state.copyWith(
        status: QuranDhikrStatus.data,
        dhikrSummary: summary,
        isRefreshing: false,
        clearError: true,
      );
    } catch (e) {
      if (!mounted || requestId != _dhikrRequestId) return;
      state = state.copyWith(
        error: e,
        isRefreshing: false,
      );
    }
  }

  /// Coalesced data change signal (triggered by external modules or day rollover).
  void notifyDataChanged() {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(coalescingDelay, () {
      if (mounted) {
        loadAll();
      }
    });
  }

  /// Manual refresh handler (e.g. from pull-to-refresh).
  Future<void> refresh() => loadAll(forceRefresh: true);

  @override
  void dispose() {
    _debounceTimer?.cancel();
    super.dispose();
  }
}

/// Global provider for QuranDhikrNotifier.
final quranDhikrNotifierProvider =
    StateNotifierProvider<QuranDhikrNotifier, QuranDhikrState>((ref) {
  final clock = ref.watch(reportsClockProvider);
  final getQuranSummary = ref.watch(getQuranProgressSummaryUseCaseProvider);
  final getDhikrSummary = ref.watch(getDhikrProgressSummaryUseCaseProvider);

  final notifier = QuranDhikrNotifier(
    getQuranSummaryUseCase: getQuranSummary,
    getDhikrSummaryUseCase: getDhikrSummary,
    clock: clock,
  );

  // Day rollover listener
  ref.listen<DateTime>(dayRolloverProvider, (previous, next) {
    if (previous != next) {
      notifier.loadAll(forceRefresh: true);
    }
  });

  // External change listeners (gated so unit tests without Hive don't trigger Hive box lookups)
  final enableExternalListeners = ref.watch(reportsEnableListenersProvider);
  if (enableExternalListeners) {
    ref.listen(zikrStateNotifierProvider, (previous, next) {
      notifier.notifyDataChanged();
    });

    ref.listen(quranHomeNotifierProvider, (previous, next) {
      notifier.notifyDataChanged();
    });

    ref.listen(readingProgressNotifierProvider, (previous, next) {
      notifier.notifyDataChanged();
    });

    ref.listen(readingGoalNotifierProvider, (previous, next) {
      notifier.notifyDataChanged();
    });
  }

  return notifier;
});
