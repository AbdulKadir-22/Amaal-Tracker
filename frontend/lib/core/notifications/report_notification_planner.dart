import 'notification_ids.dart';
import 'notification_payload.dart';

class ScheduledReportEntry {
  final int notificationId;
  final DateTime scheduledTime;
  final String title;
  final String body;
  final NotificationPayload payload;

  const ScheduledReportEntry({
    required this.notificationId,
    required this.scheduledTime,
    required this.title,
    required this.body,
    required this.payload,
  });
}

class ReportNotificationPlanner {
  /// Default report hour: 21 (9:00 PM local time).
  static const int reportHour = 21;
  static const int reportMinute = 0;

  /// Builds a dynamic 7-day rolling window of daily reports.
  /// For today: incorporates live stats (prayers completed, zikr count, streak).
  /// For future days: uses generic motivating copy.
  List<ScheduledReportEntry> planReportWindow({
    required DateTime startDate,
    required DateTime currentTime,
    required int prayersCompletedToday,
    required int zikrCountToday,
    required int currentStreak,
    int windowDays = 7,
  }) {
    final planned = <ScheduledReportEntry>[];

    for (int i = 0; i < windowDays; i++) {
      final date = DateTime(startDate.year, startDate.month, startDate.day + i);
      final scheduledTime =
          DateTime(date.year, date.month, date.day, reportHour, reportMinute);

      // If scheduled time has already passed for today, skip it
      if (scheduledTime.isBefore(currentTime)) {
        continue;
      }

      final id = NotificationIds.forReport(date);

      final String body;
      if (i == 0) {
        // Dynamic honest text for today
        body = _buildTodayReportBody(
          prayersCompleted: prayersCompletedToday,
          zikrCount: zikrCountToday,
          streak: currentStreak,
        );
      } else {
        // Future days
        body = 'Check how your day went in Amaal Tracker.';
      }

      planned.add(
        ScheduledReportEntry(
          notificationId: id,
          scheduledTime: scheduledTime,
          title: 'Daily Progress Report',
          body: body,
          payload: const NotificationPayload(
            type: 'report',
            route: '/reports',
          ),
        ),
      );
    }

    return planned;
  }

  String _buildTodayReportBody({
    required int prayersCompleted,
    required int zikrCount,
    required int streak,
  }) {
    final List<String> segments = [];

    if (prayersCompleted > 0) {
      segments.add('$prayersCompleted/5 prayers');
    }
    if (zikrCount > 0) {
      segments.add('$zikrCount dhikr');
    }

    if (segments.isEmpty) {
      return "Reflect on your day and check your progress in Amaal Tracker.";
    }

    final statsText = segments.join(', ');
    if (streak > 1) {
      return 'Completed $statsText today. Keep your $streak-day streak going! ✨';
    } else {
      return 'Completed $statsText today. Great effort on your spiritual journey! 💚';
    }
  }
}
