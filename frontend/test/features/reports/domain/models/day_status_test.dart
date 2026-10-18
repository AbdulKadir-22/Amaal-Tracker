import 'package:flutter_test/flutter_test.dart';
import 'package:amaal_tracker/features/reports/domain/models/daily_completion_stats.dart';
import 'package:amaal_tracker/features/reports/domain/models/day_status.dart';

void main() {
  final fixedToday = DateTime(2025, 5, 10);

  group('DayStatus', () {
    test('marks future dates as empty', () {
      final tomorrow = fixedToday.add(const Duration(days: 1));
      final stats = DailyCompletionStats(
        date: tomorrow,
        completed: 0,
      );

      final status = DayStatus.fromDailyStats(stats, today: fixedToday);
      expect(status.state, DayCompletionState.empty);
      expect(status.isFuture, true);
      expect(status.isToday, false);
      expect(status.isQualifying, false);
    });

    test('marks 100% completed day as complete (qualifying)', () {
      final pastDate = fixedToday.subtract(const Duration(days: 1));
      final stats = DailyCompletionStats(
        date: pastDate,
        completed: 5,
      );

      final status = DayStatus.fromDailyStats(stats, today: fixedToday);
      expect(status.state, DayCompletionState.complete);
      expect(status.isQualifying, true);
      expect(status.completionPercent, 100.0);
    });

    test('marks partially completed day as partial', () {
      final pastDate = fixedToday.subtract(const Duration(days: 1));
      final stats = DailyCompletionStats(
        date: pastDate,
        completed: 3,
        missed: 2,
      );

      final status = DayStatus.fromDailyStats(stats, today: fixedToday);
      expect(status.state, DayCompletionState.partial);
      expect(status.isQualifying, false);
      expect(status.completionPercent, 60.0);
    });

    test('marks 0% past day as none', () {
      final pastDate = fixedToday.subtract(const Duration(days: 1));
      final stats = DailyCompletionStats(
        date: pastDate,
        completed: 0,
        missed: 5,
      );

      final status = DayStatus.fromDailyStats(stats, today: fixedToday);
      expect(status.state, DayCompletionState.none);
      expect(status.isQualifying, false);
    });

    test('excludes skipped items from countedTotal denominator', () {
      final pastDate = fixedToday.subtract(const Duration(days: 1));
      final stats = DailyCompletionStats(
        date: pastDate,
        completed: 4,
        skipped: 1, // 4 completed, 1 skipped => 4 / (5-1) = 100%
      );

      final status = DayStatus.fromDailyStats(stats, today: fixedToday);
      expect(status.state, DayCompletionState.complete);
      expect(status.completionPercent, 100.0);
      expect(status.countedTotal, 4);
    });

    test('transparent day with countedTotal <= 0 is marked empty', () {
      final pastDate = fixedToday.subtract(const Duration(days: 1));
      final stats = DailyCompletionStats(
        date: pastDate,
        completed: 0,
        skipped: 5,
      );

      final status = DayStatus.fromDailyStats(stats, today: fixedToday);
      expect(status.state, DayCompletionState.empty);
      expect(status.countedTotal, 0);
    });
  });
}
