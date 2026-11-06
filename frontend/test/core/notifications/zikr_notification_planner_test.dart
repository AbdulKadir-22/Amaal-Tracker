import 'package:flutter_test/flutter_test.dart';
import 'package:amaal_tracker/core/notifications/zikr_notification_planner.dart';
import 'package:amaal_tracker/features/zikr/domain/entities/zikr_reminder_entity.dart';

void main() {
  group('ZikrNotificationPlanner Tests', () {
    final planner = ZikrNotificationPlanner();

    test('Plans single daily repeating reminder when repeatDays is empty', () {
      final reminders = [
        const ZikrReminderEntity(
          id: 'rem_1',
          zikrId: 'subhanallah',
          title: 'Morning Dhikr',
          time: '07:30 AM',
          repeatDays: [],
          enabled: true,
        ),
      ];

      final planned = planner.planReminders(reminders);
      expect(planned.length, equals(1));
      expect(planned.first.hour, equals(7));
      expect(planned.first.minute, equals(30));
      expect(planned.first.weekday, isNull);
    });

    test('Plans single daily repeating reminder when repeatDays contains all 7 days', () {
      final reminders = [
        const ZikrReminderEntity(
          id: 'rem_before_sleep',
          zikrId: 'default_lailahaillallah',
          title: 'Before Sleep',
          description: 'Dhikr before going to sleep',
          time: '10:30 PM',
          repeatDays: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
          enabled: true,
        ),
      ];

      final planned = planner.planReminders(reminders);
      // Critical check: Exactly ONE notification entry is planned, not 7 duplicate weekly notifications
      expect(planned.length, equals(1));
      expect(planned.first.hour, equals(22));
      expect(planned.first.minute, equals(30));
      expect(planned.first.weekday, isNull);
      expect(planned.first.title, equals('Before Sleep'));
    });

    test('Plans weekly notifications for specific repeat days', () {
      final reminders = [
        const ZikrReminderEntity(
          id: 'rem_2',
          zikrId: 'alhamdulillah',
          title: 'Selected Days Dhikr',
          time: '06:15 PM',
          repeatDays: ['Monday', 'Friday', 'Sunday'],
          enabled: true,
        ),
      ];

      final planned = planner.planReminders(reminders);
      expect(planned.length, equals(3));
      expect(planned.every((e) => e.hour == 18 && e.minute == 15), isTrue);
      final weekdays = planned.map((e) => e.weekday).toSet();
      expect(weekdays, containsAll([1, 5, 7]));
    });

    test('Omits disabled reminders from planning', () {
      final reminders = [
        const ZikrReminderEntity(
          id: 'rem_3',
          zikrId: 'allahuakbar',
          title: 'Disabled Dhikr',
          time: '09:00 PM',
          repeatDays: ['Monday'],
          enabled: false,
        ),
      ];

      final planned = planner.planReminders(reminders);
      expect(planned, isEmpty);
    });

    test('getNotificationIdsForReminder returns all possible notification IDs', () {
      final ids = planner.getNotificationIdsForReminder('rem_test');
      expect(ids.length, equals(8));
      expect(ids.toSet().length, equals(8));
    });
  });
}
