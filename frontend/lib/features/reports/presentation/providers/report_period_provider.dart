import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/di/providers.dart' show dayRolloverProvider, preferenceServiceProvider;
import '../../../../core/storage/preference_service.dart';
import '../../domain/models/report_date_range.dart';
import '../../domain/models/report_period.dart';

/// State of the active reports period navigation.
@immutable
class ReportPeriodState {
  /// The active report period (daily, weekly, monthly, yearly).
  final ReportPeriod period;

  /// The active anchor date (normalized to 00:00 local).
  final DateTime anchor;

  /// The calculated [ReportDateRange] derived for [period] and [anchor].
  final ReportDateRange range;

  /// Whether the user can navigate to the previous period.
  /// (Always true in calendar navigation).
  final bool canGoPrevious;

  /// Whether the user can navigate to the next period.
  /// False if next period starts in the future relative to today.
  final bool canGoNext;

  /// Whether the current range contains today.
  final bool isCurrent;

  const ReportPeriodState({
    required this.period,
    required this.anchor,
    required this.range,
    this.canGoPrevious = true,
    required this.canGoNext,
    required this.isCurrent,
  });

  /// Factory creating state for [period] and [anchor] relative to [today].
  factory ReportPeriodState.fromPeriodAndAnchor({
    required ReportPeriod period,
    required DateTime anchor,
    required DateTime today,
    int weekStartDay = DateTime.monday,
  }) {
    final normAnchor = DateTime(anchor.year, anchor.month, anchor.day);
    final normToday = DateTime(today.year, today.month, today.day);

    // Guard against future anchor (clamp to today)
    final safeAnchor = normAnchor.isAfter(normToday) ? normToday : normAnchor;

    final range = ReportDateRange.forPeriod(
      period,
      safeAnchor,
      weekStartDay: weekStartDay,
    );

    return ReportPeriodState(
      period: period,
      anchor: safeAnchor,
      range: range,
      canGoPrevious: true,
      canGoNext: range.canGoNext(today: normToday, weekStartDay: weekStartDay),
      isCurrent: range.containsDate(normToday),
    );
  }

  ReportPeriodState copyWith({
    ReportPeriod? period,
    DateTime? anchor,
    ReportDateRange? range,
    bool? canGoPrevious,
    bool? canGoNext,
    bool? isCurrent,
  }) {
    return ReportPeriodState(
      period: period ?? this.period,
      anchor: anchor ?? this.anchor,
      range: range ?? this.range,
      canGoPrevious: canGoPrevious ?? this.canGoPrevious,
      canGoNext: canGoNext ?? this.canGoNext,
      isCurrent: isCurrent ?? this.isCurrent,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReportPeriodState &&
          runtimeType == other.runtimeType &&
          period == other.period &&
          anchor == other.anchor &&
          range == other.range &&
          canGoPrevious == other.canGoPrevious &&
          canGoNext == other.canGoNext &&
          isCurrent == other.isCurrent;

  @override
  int get hashCode =>
      period.hashCode ^
      anchor.hashCode ^
      range.hashCode ^
      canGoPrevious.hashCode ^
      canGoNext.hashCode ^
      isCurrent.hashCode;
}

/// Controller managing the active [ReportPeriod] and anchor navigation.
class ReportPeriodNotifier extends StateNotifier<ReportPeriodState> {
  final DateTime Function() _clock;
  final int weekStartDay;

  ReportPeriodNotifier({
    required DateTime Function() clock,
    PreferenceService? preferenceService,
    this.weekStartDay = DateTime.monday,
    ReportPeriod initialPeriod = ReportPeriod.daily,
  })  : _clock = clock,
        super(
          ReportPeriodState.fromPeriodAndAnchor(
            period: initialPeriod,
            anchor: clock(),
            today: clock(),
            weekStartDay: weekStartDay,
          ),
        ) {
    // Optional persistence hook
    if (preferenceService != null) {
      // Future-proofing hook if period preference key is added
    }
  }

  DateTime get _today => _clock();

  /// Changes the active [ReportPeriod].
  ///
  /// Rebuilds the range keeping the current anchor date.
  void setPeriod(ReportPeriod period) {
    if (state.period == period) return;

    state = ReportPeriodState.fromPeriodAndAnchor(
      period: period,
      anchor: state.anchor,
      today: _today,
      weekStartDay: weekStartDay,
    );
  }

  /// Navigates to the immediately preceding adjacent period.
  void goToPrevious() {
    final prevRange = state.range.previous(weekStartDay: weekStartDay);
    state = ReportPeriodState.fromPeriodAndAnchor(
      period: state.period,
      anchor: prevRange.anchor,
      today: _today,
      weekStartDay: weekStartDay,
    );
  }

  /// Navigates to the immediately succeeding adjacent period.
  ///
  /// No-op if [canGoNext] is false (reports must never navigate into the future).
  void goToNext() {
    if (!state.canGoNext) return;

    final nextRange = state.range.next(weekStartDay: weekStartDay);
    state = ReportPeriodState.fromPeriodAndAnchor(
      period: state.period,
      anchor: nextRange.anchor,
      today: _today,
      weekStartDay: weekStartDay,
    );
  }

  /// Resets the anchor to today, keeping the active [ReportPeriod].
  void goToToday() {
    state = ReportPeriodState.fromPeriodAndAnchor(
      period: state.period,
      anchor: _today,
      today: _today,
      weekStartDay: weekStartDay,
    );
  }

  /// Sets an explicit anchor date (e.g. from a date picker).
  ///
  /// Clamps to today if date is in the future.
  void setAnchor(DateTime date) {
    state = ReportPeriodState.fromPeriodAndAnchor(
      period: state.period,
      anchor: date,
      today: _today,
      weekStartDay: weekStartDay,
    );
  }

  /// Handles midnight / day rollover.
  ///
  /// If the user was viewing the "current" range, shifts the range forward with today.
  /// If viewing a past range, preserves user's position without moving it.
  void handleDayRollover(DateTime newDay) {
    if (state.isCurrent) {
      state = ReportPeriodState.fromPeriodAndAnchor(
        period: state.period,
        anchor: newDay,
        today: newDay,
        weekStartDay: weekStartDay,
      );
    } else {
      // Re-evaluate canGoNext against the new today
      final normToday = DateTime(newDay.year, newDay.month, newDay.day);
      state = state.copyWith(
        canGoNext: state.range.canGoNext(today: normToday, weekStartDay: weekStartDay),
        isCurrent: state.range.containsDate(normToday),
      );
    }
  }
}

/// Provider managing the active period selection and navigation.
final reportPeriodProvider =
    StateNotifierProvider<ReportPeriodNotifier, ReportPeriodState>((ref) {
  PreferenceService? prefs;
  try {
    prefs = ref.watch(preferenceServiceProvider);
  } catch (_) {}

  final notifier = ReportPeriodNotifier(
    clock: () => ref.read(dayRolloverProvider),
    preferenceService: prefs,
  );

  // When dayRolloverProvider emits a new date, update the notifier
  ref.listen<DateTime>(dayRolloverProvider, (previous, next) {
    if (previous != next) {
      notifier.handleDayRollover(next);
    }
  });

  return notifier;
});
