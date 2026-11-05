import 'package:flutter_test/flutter_test.dart';
import 'package:amaal_tracker/core/notifications/report_notification_planner.dart';

void main() {
  group('ReportNotificationPlanner Tests', () {
    final planner = ReportNotificationPlanner();

    test('Plans 7-day rolling window at 21:00 with dynamic honest today text', () {
      final startDate = DateTime(2026, 10, 28);
      final currentTime = DateTime(2026, 10, 28, 12, 0); // Before 9 PM

      final planned = planner.planReportWindow(
        startDate: startDate,
        currentTime: currentTime,
        prayersCompletedToday: 4,
        zikrCountToday: 150,
        currentStreak: 5,
        windowDays: 7,
      );

      expect(planned.length, equals(7));
      expect(planned.first.scheduledTime.hour, equals(21));
      expect(planned.first.scheduledTime.minute, equals(0));

      // Dynamic today text
      expect(planned.first.body, contains('4/5 prayers'));
      expect(planned.first.body, contains('150 dhikr'));
      expect(planned.first.body, contains('5-day streak'));

      // Future days generic text
      expect(planned[1].body, equals('Check how your day went in Amaal Tracker.'));
    });

    test('Skips today if 9:00 PM has already passed', () {
      final startDate = DateTime(2026, 10, 28);
      final currentTime = DateTime(2026, 10, 28, 21, 30); // Past 9:00 PM

      final planned = planner.planReportWindow(
        startDate: startDate,
        currentTime: currentTime,
        prayersCompletedToday: 5,
        zikrCountToday: 300,
        currentStreak: 6,
        windowDays: 7,
      );

      expect(planned.length, equals(6)); // Today skipped
      expect(planned.first.scheduledTime.day, equals(29));
    });
  });
}
