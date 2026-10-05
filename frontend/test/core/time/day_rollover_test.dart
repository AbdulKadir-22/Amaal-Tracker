import 'package:amaal_tracker/core/time/day_rollover.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('untilNextMidnight', () {
    test('returns the remaining time from mid-day', () {
      final now = DateTime(2026, 10, 2, 12, 30);
      expect(
        untilNextMidnight(now),
        equals(const Duration(hours: 11, minutes: 30)),
      );
    });

    test('returns one minute from 23:59', () {
      final now = DateTime(2026, 10, 2, 23, 59);
      expect(untilNextMidnight(now), equals(const Duration(minutes: 1)));
    });

    test('returns a full day at exactly midnight', () {
      final now = DateTime(2026, 10, 2);
      expect(untilNextMidnight(now), equals(const Duration(days: 1)));
    });

    test('crosses into the next month and year', () {
      expect(
        untilNextMidnight(DateTime(2026, 12, 31, 23, 0)),
        equals(const Duration(hours: 1)),
      );
    });
  });

  group('DayRolloverNotifier', () {
    late DateTime clock;
    late DayRolloverNotifier notifier;

    setUp(() {
      clock = DateTime(2026, 10, 2, 9, 15);
      notifier = DayRolloverNotifier(clock: () => clock);
      addTearDown(notifier.dispose);
    });

    test('starts on the current day normalized to midnight', () {
      expect(notifier.state, equals(DateTime(2026, 10, 2)));
      expect(notifier.today, equals(DateTime(2026, 10, 2)));
    });

    test('keeps the same day when checked before midnight', () {
      clock = DateTime(2026, 10, 2, 23, 59, 59);
      notifier.checkForRollover();
      expect(notifier.state, equals(DateTime(2026, 10, 2)));
    });

    test('advances to the new day once midnight has passed', () {
      clock = DateTime(2026, 10, 3, 0, 0, 1);
      notifier.checkForRollover();
      expect(notifier.state, equals(DateTime(2026, 10, 3)));
    });

    test('rolls over repeatedly on consecutive days', () {
      clock = DateTime(2026, 10, 3, 8, 0);
      notifier.checkForRollover();
      clock = DateTime(2026, 10, 4, 8, 0);
      notifier.checkForRollover();

      expect(notifier.state, equals(DateTime(2026, 10, 4)));
    });
  });
}
