import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import 'package:amaal_tracker/core/location/location_service.dart';
import 'package:amaal_tracker/core/notifications/notification_gateway.dart';
import 'package:amaal_tracker/core/notifications/notification_ids.dart';
import 'package:amaal_tracker/core/notifications/notification_scheduler.dart';
import 'package:amaal_tracker/core/permissions/permission_service.dart';
import 'package:amaal_tracker/core/storage/preference_service.dart';
import 'package:amaal_tracker/features/notifications/domain/entities/notification_entity.dart';
import 'package:amaal_tracker/features/notifications/domain/repositories/notification_repository.dart';
import 'package:amaal_tracker/features/zikr/domain/entities/zikr_reminder_entity.dart';
import 'package:amaal_tracker/features/zikr/domain/repositories/zikr_repository.dart';

class ScheduledCallRecord {
  final int id;
  final String? title;
  final String? body;
  final tz.TZDateTime scheduledDate;
  final DateTimeComponents? matchDateTimeComponents;

  ScheduledCallRecord({
    required this.id,
    this.title,
    this.body,
    required this.scheduledDate,
    this.matchDateTimeComponents,
  });
}

class FakeNotificationGateway implements NotificationGateway {
  final List<ScheduledCallRecord> scheduledCalls = [];
  final Set<int> cancelledIds = {};

  @override
  Future<void> zonedSchedule(
    int id,
    String? title,
    String? body,
    tz.TZDateTime scheduledDate,
    NotificationDetails notificationDetails, {
    required AndroidScheduleMode androidScheduleMode,
    required UILocalNotificationDateInterpretation uiLocalNotificationDateInterpretation,
    DateTimeComponents? matchDateTimeComponents,
    String? payload,
  }) async {
    scheduledCalls.add(
      ScheduledCallRecord(
        id: id,
        title: title,
        body: body,
        scheduledDate: scheduledDate,
        matchDateTimeComponents: matchDateTimeComponents,
      ),
    );
  }

  @override
  Future<void> cancel(int id) async {
    cancelledIds.add(id);
    scheduledCalls.removeWhere((c) => c.id == id);
  }

  @override
  Future<void> cancelAll() async {
    cancelledIds.addAll(scheduledCalls.map((c) => c.id));
    scheduledCalls.clear();
  }

  @override
  Future<List<PendingNotificationRequest>> pendingNotificationRequests() async {
    return scheduledCalls
        .map((c) => PendingNotificationRequest(c.id, c.title, c.body, null))
        .toList();
  }

  @override
  Future<void> show(
    int id,
    String? title,
    String? body, {
    NotificationDetails? notificationDetails,
    String? payload,
  }) async {}
}

class FakePermissionService implements PermissionService {
  @override
  Future<bool> canScheduleExactNotifications() async => true;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakePreferenceService implements PreferenceService {
  bool zikrEnabled = true;
  bool masterDisabled = false;

  @override
  bool getZikrNotificationEnabled() => zikrEnabled;

  @override
  bool getSalahNotificationEnabled() => false;

  @override
  bool getDailyReportNotificationEnabled() => false;

  @override
  bool getMasterNotificationsDisabled() => masterDisabled;

  @override
  bool areNotificationsAllowed() => !masterDisabled;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeLocationService implements LocationService {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeNotificationRepository implements NotificationRepository {
  final List<NotificationEntity> list = [];

  @override
  Future<List<NotificationEntity>> getNotifications() async => list;

  @override
  Future<void> saveNotifications(List<NotificationEntity> notifications) async {
    list.addAll(notifications);
  }

  @override
  Future<void> migrateAndCleanSeededNotifications() async {}

  @override
  Future<List<NotificationEntity>> materializeFiredLedgerEntries(DateTime now) async => [];

  @override
  Future<void> removeLedgerEntries(Iterable<int> notificationIds) async {}

  @override
  Future<void> recordScheduledInLedger(dynamic entry) async {}

  @override
  Future<void> recordScheduledBatchInLedger(dynamic entries) async {}

  @override
  Future<void> clearLedger() async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeZikrRepository implements ZikrRepository {
  List<ZikrReminderEntity> reminders = [];

  @override
  Future<List<ZikrReminderEntity>> getReminders() async => reminders;

  @override
  Future<void> addReminder(ZikrReminderEntity reminder) async {
    reminders.add(reminder);
  }

  @override
  Future<void> updateReminder(ZikrReminderEntity reminder) async {
    final idx = reminders.indexWhere((r) => r.id == reminder.id);
    if (idx != -1) {
      reminders[idx] = reminder;
    } else {
      reminders.add(reminder);
    }
  }

  @override
  Future<void> deleteReminder(String id) async {
    reminders.removeWhere((r) => r.id == id);
  }

  @override
  Future<void> toggleReminder(String id, bool enabled) async {
    final idx = reminders.indexWhere((r) => r.id == id);
    if (idx != -1) {
      reminders[idx] = reminders[idx].copyWith(enabled: enabled);
    }
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  tz.initializeTimeZones();

  late FakeNotificationGateway gateway;
  late FakePermissionService permissionService;
  late FakePreferenceService preferenceService;
  late FakeLocationService locationService;
  late FakeZikrRepository zikrRepository;
  late FakeNotificationRepository notificationRepository;
  late NotificationScheduler scheduler;

  setUp(() {
    gateway = FakeNotificationGateway();
    permissionService = FakePermissionService();
    preferenceService = FakePreferenceService();
    locationService = FakeLocationService();
    zikrRepository = FakeZikrRepository();
    notificationRepository = FakeNotificationRepository();

    scheduler = NotificationScheduler(
      gateway: gateway,
      permissionService: permissionService,
      preferenceService: preferenceService,
      locationService: locationService,
      zikrRepository: zikrRepository,
      notificationRepository: notificationRepository,
    );
  });

  group('NotificationScheduler Dhikr Duplicate Prevention Tests', () {
    test('Daily reminder (repeatDays with 7 days) schedules EXACTLY 1 notification with DateTimeComponents.time', () async {
      zikrRepository.reminders = [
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

      await scheduler.rescheduleZikr();

      // Crucial test: Exactly 1 notification, NOT 7!
      expect(gateway.scheduledCalls.length, equals(1));
      final scheduled = gateway.scheduledCalls.first;
      expect(scheduled.id, equals(NotificationIds.forZikr('rem_before_sleep', 0)));
      expect(scheduled.title, equals('Before Sleep'));
      expect(scheduled.matchDateTimeComponents, equals(DateTimeComponents.time));
    });

    test('All Dhikr categories (Morning, Evening, Sleep, Custom) schedule exactly 1 notification each when daily', () async {
      zikrRepository.reminders = [
        const ZikrReminderEntity(
          id: 'rem_morning',
          zikrId: 'default_subhanallah',
          title: 'Morning Dhikr',
          time: '07:00 AM',
          repeatDays: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
          enabled: true,
        ),
        const ZikrReminderEntity(
          id: 'rem_evening',
          zikrId: 'default_alhamdulillah',
          title: 'Evening Dhikr',
          time: '06:30 PM',
          repeatDays: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
          enabled: true,
        ),
        const ZikrReminderEntity(
          id: 'rem_before_sleep',
          zikrId: 'default_lailahaillallah',
          title: 'Before Sleep',
          time: '10:30 PM',
          repeatDays: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
          enabled: true,
        ),
        const ZikrReminderEntity(
          id: 'rem_custom',
          zikrId: 'custom_dhikr',
          title: 'Custom Dhikr',
          time: '02:15 PM',
          repeatDays: [],
          enabled: true,
        ),
      ];

      await scheduler.rescheduleZikr();

      // Exactly 4 notifications total (1 per reminder), distinct IDs
      expect(gateway.scheduledCalls.length, equals(4));
      final ids = gateway.scheduledCalls.map((c) => c.id).toSet();
      expect(ids.length, equals(4));
    });

    test('Repeated invocations of rescheduleZikr (idempotency) maintain exact 1 notification without duplicates', () async {
      zikrRepository.reminders = [
        const ZikrReminderEntity(
          id: 'rem_before_sleep',
          zikrId: 'default_lailahaillallah',
          title: 'Before Sleep',
          time: '10:30 PM',
          repeatDays: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
          enabled: true,
        ),
      ];

      // Invoke 5 times in a row
      await scheduler.rescheduleZikr();
      await scheduler.rescheduleZikr();
      await scheduler.rescheduleZikr();
      await scheduler.rescheduleZikr();
      await scheduler.rescheduleZikr();

      expect(gateway.scheduledCalls.length, equals(1));
    });

    test('Weekday specific reminders schedule only on future target weekdays', () async {
      zikrRepository.reminders = [
        const ZikrReminderEntity(
          id: 'rem_weekend',
          zikrId: 'default_subhanallah',
          title: 'Weekend Dhikr',
          time: '09:00 AM',
          repeatDays: ['Sat', 'Sun'],
          enabled: true,
        ),
      ];

      await scheduler.rescheduleZikr();

      expect(gateway.scheduledCalls.length, equals(2));
      for (final call in gateway.scheduledCalls) {
        expect(call.matchDateTimeComponents, equals(DateTimeComponents.dayOfWeekAndTime));
        expect(call.scheduledDate.isAfter(tz.TZDateTime.now(tz.local)), isTrue);
      }
    });

    test('Disabling a reminder cancels its pending notifications', () async {
      final rem = const ZikrReminderEntity(
        id: 'rem_before_sleep',
        zikrId: 'default_lailahaillallah',
        title: 'Before Sleep',
        time: '10:30 PM',
        repeatDays: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
        enabled: true,
      );
      zikrRepository.reminders = [rem];
      await scheduler.rescheduleZikr();
      expect(gateway.scheduledCalls.length, equals(1));

      // Disable it
      await zikrRepository.toggleReminder('rem_before_sleep', false);
      await scheduler.rescheduleZikr();
      expect(gateway.scheduledCalls.length, equals(0));
    });

    test('Deleting a reminder cancels its pending notifications even after deletion from database', () async {
      final rem = const ZikrReminderEntity(
        id: 'rem_before_sleep',
        zikrId: 'default_lailahaillallah',
        title: 'Before Sleep',
        time: '10:30 PM',
        repeatDays: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
        enabled: true,
      );
      zikrRepository.reminders = [rem];
      await scheduler.rescheduleZikr();
      expect(gateway.scheduledCalls.length, equals(1));

      // Delete from repository
      await zikrRepository.deleteReminder('rem_before_sleep');
      await scheduler.rescheduleZikr();
      expect(gateway.scheduledCalls.length, equals(0));
    });

    test('Concurrent rescheduleAll calls are serialized and produce no duplicate notifications', () async {
      zikrRepository.reminders = [
        const ZikrReminderEntity(
          id: 'rem_before_sleep',
          zikrId: 'default_lailahaillallah',
          title: 'Before Sleep',
          time: '10:30 PM',
          repeatDays: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
          enabled: true,
        ),
      ];

      // Fire 10 concurrent rescheduling requests simultaneously
      await Future.wait([
        scheduler.rescheduleAll(),
        scheduler.rescheduleAll(),
        scheduler.rescheduleAll(),
        scheduler.rescheduleAll(),
        scheduler.rescheduleAll(),
      ]);

      expect(gateway.scheduledCalls.length, equals(1));
    });
  });
}
