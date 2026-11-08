import 'package:flutter/material.dart';
import '../../features/zikr/domain/entities/zikr_reminder_entity.dart';
import 'notification_ids.dart';
import 'notification_payload.dart';

class ScheduledZikrEntry {
  final int notificationId;
  final int hour;
  final int minute;
  final int? weekday; // 1 = Monday .. 7 = Sunday, or null for daily
  final String title;
  final String body;
  final NotificationPayload payload;

  const ScheduledZikrEntry({
    required this.notificationId,
    required this.hour,
    required this.minute,
    this.weekday,
    required this.title,
    required this.body,
    required this.payload,
  });
}

class ZikrNotificationPlanner {
  static const Map<String, int> _dayNameToWeekday = {
    'mon': 1,
    'monday': 1,
    'tue': 2,
    'tuesday': 2,
    'wed': 3,
    'wednesday': 3,
    'thu': 4,
    'thursday': 4,
    'fri': 5,
    'friday': 5,
    'sat': 6,
    'saturday': 6,
    'sun': 7,
    'sunday': 7,
  };

  /// Plans notifications for enabled zikr reminders.
  List<ScheduledZikrEntry> planReminders(List<ZikrReminderEntity> reminders) {
    final planned = <ScheduledZikrEntry>[];

    for (final rem in reminders) {
      if (!rem.enabled) continue;

      final timeOfDay = _parseTimeOfDay(rem.time);
      if (timeOfDay == null) continue;

      final title = rem.title.trim().isNotEmpty ? rem.title : 'Dhikr Reminder';
      final body = (rem.description != null && rem.description!.trim().isNotEmpty)
          ? rem.description!
          : "Don't forget to do your daily dhikr. Keep your heart connected.";

      final targetRoute = rem.zikrId.isNotEmpty
          ? '/zikr/counter'
          : '/zikr';

      final payload = NotificationPayload(
        type: 'zikr',
        route: targetRoute,
        entityId: rem.zikrId.isNotEmpty ? rem.zikrId : null,
      );

      final days = rem.repeatDays;
      final uniqueWeekdays = <int>{};
      for (final dayStr in days) {
        final normalized = dayStr.trim().toLowerCase();
        final weekday = _dayNameToWeekday[normalized];
        if (weekday != null) {
          uniqueWeekdays.add(weekday);
        }
      }

      // If repeatDays is empty OR contains all 7 days of the week, it's a daily reminder.
      // Schedule exactly ONE daily recurring notification (weekday: null, NotificationIds.forZikr(id, 0))
      // instead of 7 separate weekly notifications that all trigger today.
      final isDaily = uniqueWeekdays.isEmpty || uniqueWeekdays.length == 7;

      if (isDaily) {
        // Daily repeating
        final id = NotificationIds.forZikr(rem.id, 0);
        planned.add(
          ScheduledZikrEntry(
            notificationId: id,
            hour: timeOfDay.hour,
            minute: timeOfDay.minute,
            weekday: null,
            title: title,
            body: body,
            payload: payload,
          ),
        );
      } else {
        // Schedule weekly repeating per specified day
        final sortedWeekdays = uniqueWeekdays.toList()..sort();
        for (final weekday in sortedWeekdays) {
          final id = NotificationIds.forZikr(rem.id, weekday);
          planned.add(
            ScheduledZikrEntry(
              notificationId: id,
              hour: timeOfDay.hour,
              minute: timeOfDay.minute,
              weekday: weekday,
              title: title,
              body: body,
              payload: payload,
            ),
          );
        }
      }
    }

    return planned;
  }

  /// Cancels all possible notification IDs for a given reminder ID across all weekdays (0..7).
  List<int> getNotificationIdsForReminder(String reminderId) {
    return List.generate(8, (index) => NotificationIds.forZikr(reminderId, index));
  }

  TimeOfDay? _parseTimeOfDay(String timeStr) {
    try {
      final parts = timeStr.trim().split(' ');
      if (parts.length != 2) return null;
      final timeComponent = parts[0].split(':');
      var hour = int.parse(timeComponent[0]);
      final minute = int.parse(timeComponent[1]);
      final period = parts[1].toUpperCase();

      if (period == 'PM' && hour < 12) hour += 12;
      if (period == 'AM' && hour == 12) hour = 0;

      return TimeOfDay(hour: hour, minute: minute);
    } catch (_) {
      return null;
    }
  }
}
