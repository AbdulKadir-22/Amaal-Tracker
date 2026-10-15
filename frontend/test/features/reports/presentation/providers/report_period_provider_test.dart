import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:amaal_tracker/app/di/providers.dart' show dayRolloverProvider;
import 'package:amaal_tracker/core/time/day_rollover.dart';
import 'package:amaal_tracker/features/reports/domain/models/report_period.dart';
import 'package:amaal_tracker/features/reports/presentation/providers/report_period_provider.dart';

void main() {
  group('ReportPeriodNotifier and reportPeriodProvider', () {
    final fixedToday = DateTime(2026, 10, 15, 10, 0); // Thursday

    test('default state is daily with anchor equal to today', () {
      final container = ProviderContainer(
        overrides: [
          dayRolloverProvider.overrideWith((ref) => _FixedDayRolloverNotifier(fixedToday)),
        ],
      );
      addTearDown(container.dispose);

      final state = container.read(reportPeriodProvider);
      expect(state.period, equals(ReportPeriod.daily));
      expect(state.anchor, equals(DateTime(2026, 10, 15)));
      expect(state.range.start, equals(DateTime(2026, 10, 15)));
      expect(state.range.end, equals(DateTime(2026, 10, 15)));
      expect(state.isCurrent, isTrue);
      expect(state.canGoNext, isFalse); // Cannot navigate into future
      expect(state.canGoPrevious, isTrue);
    });

    test('setPeriod keeps the anchor date and rebuilds the range', () {
      final container = ProviderContainer(
        overrides: [
          dayRolloverProvider.overrideWith((ref) => _FixedDayRolloverNotifier(fixedToday)),
        ],
      );
      addTearDown(container.dispose);

      final notifier = container.read(reportPeriodProvider.notifier);

      // Switch to weekly
      notifier.setPeriod(ReportPeriod.weekly);
      var state = container.read(reportPeriodProvider);
      expect(state.period, equals(ReportPeriod.weekly));
      expect(state.anchor, equals(DateTime(2026, 10, 15)));
      expect(state.range.start, equals(DateTime(2026, 10, 12))); // Monday
      expect(state.range.end, equals(DateTime(2026, 10, 18))); // Sunday
      expect(state.isCurrent, isTrue);

      // Switch to monthly
      notifier.setPeriod(ReportPeriod.monthly);
      state = container.read(reportPeriodProvider);
      expect(state.period, equals(ReportPeriod.monthly));
      expect(state.range.start, equals(DateTime(2026, 10, 1)));
      expect(state.range.end, equals(DateTime(2026, 10, 31)));

      // Switch to yearly
      notifier.setPeriod(ReportPeriod.yearly);
      state = container.read(reportPeriodProvider);
      expect(state.period, equals(ReportPeriod.yearly));
      expect(state.range.start, equals(DateTime(2026, 1, 1)));
      expect(state.range.end, equals(DateTime(2026, 12, 31)));
    });

    test('next is blocked on current range; previous then next returns to original', () {
      final container = ProviderContainer(
        overrides: [
          dayRolloverProvider.overrideWith((ref) => _FixedDayRolloverNotifier(fixedToday)),
        ],
      );
      addTearDown(container.dispose);

      final notifier = container.read(reportPeriodProvider.notifier);
      final initialState = container.read(reportPeriodProvider);

      // Attempting goToNext when canGoNext is false is a no-op
      expect(initialState.canGoNext, isFalse);
      notifier.goToNext();
      expect(container.read(reportPeriodProvider), equals(initialState));

      // Go previous (yesterday)
      notifier.goToPrevious();
      final yesterdayState = container.read(reportPeriodProvider);
      expect(yesterdayState.anchor, equals(DateTime(2026, 10, 14)));
      expect(yesterdayState.canGoNext, isTrue);
      expect(yesterdayState.isCurrent, isFalse);

      // Go next (restores today)
      notifier.goToNext();
      final restoredState = container.read(reportPeriodProvider);
      expect(restoredState.anchor, equals(DateTime(2026, 10, 15)));
      expect(restoredState.isCurrent, isTrue);
      expect(restoredState.canGoNext, isFalse);
    });

    test('goToToday resets anchor to today while preserving active period', () {
      final container = ProviderContainer(
        overrides: [
          dayRolloverProvider.overrideWith((ref) => _FixedDayRolloverNotifier(fixedToday)),
        ],
      );
      addTearDown(container.dispose);

      final notifier = container.read(reportPeriodProvider.notifier);
      notifier.setPeriod(ReportPeriod.weekly);

      // Navigate back 3 weeks
      notifier.goToPrevious();
      notifier.goToPrevious();
      notifier.goToPrevious();
      expect(container.read(reportPeriodProvider).isCurrent, isFalse);

      // Reset to today
      notifier.goToToday();
      final state = container.read(reportPeriodProvider);
      expect(state.period, equals(ReportPeriod.weekly));
      expect(state.isCurrent, isTrue);
      expect(state.anchor, equals(DateTime(2026, 10, 15)));
    });

    test('month and year boundary navigation', () {
      final janAnchor = DateTime(2026, 1, 15);
      final container = ProviderContainer(
        overrides: [
          dayRolloverProvider.overrideWith((ref) => _FixedDayRolloverNotifier(janAnchor)),
        ],
      );
      addTearDown(container.dispose);

      final notifier = container.read(reportPeriodProvider.notifier);
      notifier.setPeriod(ReportPeriod.monthly);

      // Jan 2026 -> previous -> Dec 2025
      notifier.goToPrevious();
      var state = container.read(reportPeriodProvider);
      expect(state.range.start, equals(DateTime(2025, 12, 1)));
      expect(state.range.end, equals(DateTime(2025, 12, 31)));

      // Dec 2025 -> next -> Jan 2026
      notifier.goToNext();
      state = container.read(reportPeriodProvider);
      expect(state.range.start, equals(DateTime(2026, 1, 1)));
      expect(state.range.end, equals(DateTime(2026, 1, 31)));
    });

    test('midnight rollover moves current range but preserves past range', () {
      final rolloverNotifier = _FixedDayRolloverNotifier(fixedToday);
      final container = ProviderContainer(
        overrides: [
          dayRolloverProvider.overrideWith((ref) => rolloverNotifier),
        ],
      );
      addTearDown(container.dispose);

      final periodNotifier = container.read(reportPeriodProvider.notifier);

      // Case 1: user is on current range (today: Oct 15)
      expect(container.read(reportPeriodProvider).isCurrent, isTrue);

      // Midnight passes: new day is Oct 16
      final nextDay = DateTime(2026, 10, 16);
      rolloverNotifier.emitDay(nextDay);

      // Current range follows today
      var state = container.read(reportPeriodProvider);
      expect(state.anchor, equals(DateTime(2026, 10, 16)));
      expect(state.isCurrent, isTrue);
      expect(state.range.start, equals(DateTime(2026, 10, 16)));

      // Case 2: user moves to past range (Oct 10)
      periodNotifier.setAnchor(DateTime(2026, 10, 10));
      state = container.read(reportPeriodProvider);
      expect(state.isCurrent, isFalse);
      expect(state.anchor, equals(DateTime(2026, 10, 10)));

      // Midnight passes again: new day is Oct 17
      rolloverNotifier.emitDay(DateTime(2026, 10, 17));

      // Past range anchor does not move
      state = container.read(reportPeriodProvider);
      expect(state.anchor, equals(DateTime(2026, 10, 10)));
      expect(state.isCurrent, isFalse);
    });
  });
}

class _FixedDayRolloverNotifier extends DayRolloverNotifier {
  _FixedDayRolloverNotifier(DateTime initial) : super(clock: () => initial);

  void emitDay(DateTime newDay) {
    state = DayRolloverNotifier.startOfDay(newDay);
  }
}
