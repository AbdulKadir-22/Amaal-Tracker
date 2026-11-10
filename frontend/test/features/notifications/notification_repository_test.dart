import 'package:amaal_tracker/features/notifications/data/models/scheduled_notification_ledger_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:amaal_tracker/features/notifications/domain/entities/notification_entity.dart';
import 'package:amaal_tracker/features/notifications/domain/enums/notification_category.dart';
import 'package:amaal_tracker/features/notifications/domain/enums/notification_subtype.dart';
import 'package:amaal_tracker/features/notifications/data/datasources/notification_local_datasource.dart';
import 'package:amaal_tracker/features/notifications/data/models/notification_model.dart';
import 'package:amaal_tracker/features/notifications/data/repositories/notification_repository_impl.dart';

class MockNotificationLocalDataSource implements NotificationLocalDataSource {
  final Map<String, NotificationModel> _store = {};
  final Map<int, ScheduledNotificationLedgerModel> _ledger = {};

  @override
  Stream<List<NotificationModel>> watchNotifications() async* {
    yield await getNotifications();
  }

  @override
  Future<List<NotificationModel>> getNotifications() async =>
      _store.values.toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  @override
  Future<void> saveNotification(NotificationModel model) async {
    _store[model.id] = model;
  }

  @override
  Future<void> saveNotifications(List<NotificationModel> models) async {
    for (final m in models) {
      _store[m.id] = m;
    }
  }

  @override
  Future<void> markAsRead(String id) async {
    final item = _store[id];
    if (item != null) {
      _store[id] = NotificationModel(
        id: item.id,
        title: item.title,
        body: item.body,
        categoryIndex: item.categoryIndex,
        subtypeIndex: item.subtypeIndex,
        createdAt: item.createdAt,
        isRead: true,
        route: item.route,
      );
    }
  }

  @override
  Future<void> markAllAsRead() async {
    for (final id in _store.keys) {
      final item = _store[id]!;
      _store[id] = NotificationModel(
        id: item.id,
        title: item.title,
        body: item.body,
        categoryIndex: item.categoryIndex,
        subtypeIndex: item.subtypeIndex,
        createdAt: item.createdAt,
        isRead: true,
        route: item.route,
      );
    }
  }

  @override
  Future<void> deleteNotification(String id) async {
    _store.remove(id);
  }

  @override
  Future<void> clearAll() async {
    _store.clear();
  }

  @override
  Future<int> getUnreadCount() async {
    return _store.values.where((e) => !e.isRead).length;
  }

  @override
  Future<void> recordScheduledInLedger(ScheduledNotificationLedgerModel entry) async {
    _ledger[entry.notificationId] = entry;
  }

  @override
  Future<void> recordScheduledBatchInLedger(List<ScheduledNotificationLedgerModel> entries) async {
    for (final e in entries) {
      _ledger[e.notificationId] = e;
    }
  }

  @override
  Future<void> removeLedgerEntry(int notificationId) async {
    _ledger.remove(notificationId);
  }

  @override
  Future<void> removeLedgerEntries(Iterable<int> notificationIds) async {
    for (final id in notificationIds) {
      _ledger.remove(id);
    }
  }

  @override
  Future<void> clearLedger() async {
    _ledger.clear();
  }

  @override
  Future<List<ScheduledNotificationLedgerModel>> getPendingLedgerEntries() async {
    return _ledger.values.toList();
  }

  @override
  Future<List<NotificationModel>> materializeFiredLedgerEntries(DateTime now) async {
    final fired = _ledger.values.where((e) => e.fireAt.isBefore(now) || e.fireAt.isAtSameMomentAs(now)).toList();
    final materialized = <NotificationModel>[];
    for (final e in fired) {
      final dedupeId = '${e.notificationId}_${e.fireAt.millisecondsSinceEpoch}';
      if (!_store.containsKey(dedupeId)) {
        final model = NotificationModel(
          id: dedupeId,
          title: e.title,
          body: e.body,
          categoryIndex: e.categoryIndex,
          subtypeIndex: e.subtypeIndex,
          createdAt: e.fireAt,
          scheduledFor: e.fireAt,
          isRead: false,
          route: e.route,
        );
        _store[dedupeId] = model;
        materialized.add(model);
      }
      _ledger.remove(e.notificationId);
    }
    return materialized;
  }

  @override
  Future<void> migrateAndCleanSeededNotifications() async {
    _store.remove('welcome_announcement_1');
    _store.remove('update_version_1');
  }
}

void main() {
  group('NotificationRepository & Search/Filter Tests', () {
    late NotificationRepositoryImpl repository;
    late MockNotificationLocalDataSource dataSource;

    setUp(() {
      dataSource = MockNotificationLocalDataSource();
      repository = NotificationRepositoryImpl(dataSource);
    });

    test('Saves, retrieves, and updates unread count accurately', () async {
      final item1 = NotificationEntity(
        id: '1',
        title: 'Maghrib Prayer Time',
        body: "It's time for Maghrib prayer.",
        category: NotificationCategory.reminder,
        subtype: NotificationSubtype.salah,
        createdAt: DateTime.now(),
        isRead: false,
        route: '/namaz',
      );

      final item2 = NotificationEntity(
        id: '2',
        title: 'New Announcement',
        body: 'Ramadan Mode is live!',
        category: NotificationCategory.announcement,
        subtype: NotificationSubtype.announcement,
        createdAt: DateTime.now().subtract(const Duration(hours: 1)),
        isRead: false,
        route: '/notifications',
      );

      await repository.saveNotifications([item1, item2]);

      expect(await repository.getUnreadCount(), equals(2));

      await repository.markAsRead('1');
      expect(await repository.getUnreadCount(), equals(1));

      await repository.markAllAsRead();
      expect(await repository.getUnreadCount(), equals(0));
    });

    test('Filters by Category and searches query in title and body correctly', () async {
      final item1 = NotificationEntity(
        id: '1',
        title: 'Maghrib Prayer Time',
        body: "It's time for Maghrib prayer.",
        category: NotificationCategory.reminder,
        subtype: NotificationSubtype.salah,
        createdAt: DateTime.now(),
        isRead: false,
        route: '/namaz',
      );

      final item2 = NotificationEntity(
        id: '2',
        title: 'Daily Dhikr Reminder',
        body: "Don't forget morning dhikr.",
        category: NotificationCategory.reminder,
        subtype: NotificationSubtype.zikr,
        createdAt: DateTime.now().subtract(const Duration(minutes: 30)),
        isRead: false,
        route: '/zikr',
      );

      final item3 = NotificationEntity(
        id: '3',
        title: 'App Update',
        body: 'New version released.',
        category: NotificationCategory.update,
        subtype: NotificationSubtype.update,
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
        isRead: false,
        route: '/settings',
      );

      await repository.saveNotifications([item1, item2, item3]);

      // Category filter
      final reminders = await repository.searchNotifications('', category: NotificationCategory.reminder);
      expect(reminders.length, equals(2));

      final updates = await repository.searchNotifications('', category: NotificationCategory.update);
      expect(updates.length, equals(1));

      // Query filter
      final dhikrSearch = await repository.searchNotifications('dhikr');
      expect(dhikrSearch.length, equals(1));
      expect(dhikrSearch.first.id, equals('2'));

      // Both query and category
      final combined = await repository.searchNotifications('maghrib', category: NotificationCategory.reminder);
      expect(combined.length, equals(1));
      expect(combined.first.id, equals('1'));
    });

    test('Records to scheduled ledger and materializes when fireAt passes without duplicates', () async {
      final now = DateTime(2026, 11, 10, 12, 0);
      final pastTime = now.subtract(const Duration(minutes: 5));
      final futureTime = now.add(const Duration(hours: 2));

      await repository.recordScheduledBatchInLedger([
        ScheduledNotificationLedgerModel(
          notificationId: 101,
          fireAt: pastTime,
          title: 'Dhuhr Prayer Time',
          body: 'Time for prayer',
          categoryIndex: NotificationCategory.reminder.index,
          subtypeIndex: NotificationSubtype.salah.index,
          route: '/namaz',
        ),
        ScheduledNotificationLedgerModel(
          notificationId: 102,
          fireAt: futureTime,
          title: 'Asr Prayer Time',
          body: 'Upcoming prayer',
          categoryIndex: NotificationCategory.reminder.index,
          subtypeIndex: NotificationSubtype.salah.index,
          route: '/namaz',
        ),
      ]);

      expect((await repository.getPendingLedgerEntries()).length, equals(2));

      // Materialize fired alerts
      final materialized = await repository.materializeFiredLedgerEntries(now);
      expect(materialized.length, equals(1));
      expect(materialized.first.title, equals('Dhuhr Prayer Time'));
      expect(materialized.first.isRead, isFalse);

      // Remaining in ledger
      final remaining = await repository.getPendingLedgerEntries();
      expect(remaining.length, equals(1));
      expect(remaining.first.notificationId, equals(102));

      // Resuming or running again does not duplicate
      final secondRun = await repository.materializeFiredLedgerEntries(now);
      expect(secondRun, isEmpty);
      expect(await repository.getUnreadCount(), equals(1));
    });

    test('One-time migration cleans up legacy seeded announcements', () async {
      final seed1 = NotificationEntity(
        id: 'welcome_announcement_1',
        title: 'New Announcement',
        body: 'Ramadan Mode is now live!',
        category: NotificationCategory.announcement,
        subtype: NotificationSubtype.announcement,
        createdAt: DateTime.now(),
        isRead: false,
        route: '/notifications',
      );
      final real = NotificationEntity(
        id: 'real_notification_1',
        title: 'Real Alert',
        body: 'Real user alert',
        category: NotificationCategory.reminder,
        subtype: NotificationSubtype.salah,
        createdAt: DateTime.now(),
        isRead: false,
        route: '/namaz',
      );

      await repository.saveNotifications([seed1, real]);
      expect(await repository.getUnreadCount(), equals(2));

      await repository.migrateAndCleanSeededNotifications();

      final list = await repository.getNotifications();
      expect(list.length, equals(1));
      expect(list.first.id, equals('real_notification_1'));
      expect(await repository.getUnreadCount(), equals(1));
    });
  });
}
