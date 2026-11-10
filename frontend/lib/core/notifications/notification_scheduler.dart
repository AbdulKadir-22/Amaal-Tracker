import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../core/location/location_service.dart';
import '../../core/permissions/permission_service.dart';
import '../../core/storage/hive_storage_service.dart';
import '../../core/storage/preference_service.dart';
import '../../features/notifications/domain/entities/notification_entity.dart';
import '../../features/notifications/domain/enums/notification_category.dart';
import '../../features/notifications/domain/enums/notification_subtype.dart';
import '../../features/notifications/domain/repositories/notification_repository.dart';
import '../../features/reports/domain/models/report_date_range.dart';
import '../../features/reports/domain/models/report_period.dart';
import '../../features/reports/domain/usecases/get_daily_completion_stats_usecase.dart';
import '../../features/reports/domain/usecases/get_overall_streak_usecase.dart';
import '../../features/reports/domain/usecases/get_dhikr_progress_summary_usecase.dart';
import '../../features/zikr/domain/repositories/zikr_repository.dart';
import 'notification_channels.dart';
import 'notification_gateway.dart';
import 'notification_ids.dart';
import 'notification_service.dart';
import 'report_notification_planner.dart';
import 'salah_notification_planner.dart';
import 'zikr_notification_planner.dart';

class NotificationScheduler {
  final NotificationGateway _gateway;
  final PermissionService _permissionService;
  final PreferenceService _preferenceService;
  final LocationService _locationService;
  final ZikrRepository _zikrRepository;
  final NotificationRepository _notificationRepository;
  final GetDailyCompletionStatsUseCase? _dailyStatsUseCase;
  final GetOverallStreakUseCase? _overallStreakUseCase;
  final GetDhikrProgressSummaryUseCase? _dhikrSummaryUseCase;

  final SalahNotificationPlanner _salahPlanner = SalahNotificationPlanner();
  final ZikrNotificationPlanner _zikrPlanner = ZikrNotificationPlanner();
  final ReportNotificationPlanner _reportPlanner = ReportNotificationPlanner();

  Timer? _debounceTimer;
  Completer<void>? _activeRescheduleCompleter;
  bool _rerunRescheduleRequested = false;

  NotificationScheduler({
    required NotificationGateway gateway,
    required PermissionService permissionService,
    required PreferenceService preferenceService,
    required LocationService locationService,
    required ZikrRepository zikrRepository,
    required NotificationRepository notificationRepository,
    GetDailyCompletionStatsUseCase? dailyStatsUseCase,
    GetOverallStreakUseCase? overallStreakUseCase,
    GetDhikrProgressSummaryUseCase? dhikrSummaryUseCase,
  })  : _gateway = gateway,
        _permissionService = permissionService,
        _preferenceService = preferenceService,
        _locationService = locationService,
        _zikrRepository = zikrRepository,
        _notificationRepository = notificationRepository,
        _dailyStatsUseCase = dailyStatsUseCase,
        _overallStreakUseCase = overallStreakUseCase,
        _dhikrSummaryUseCase = dhikrSummaryUseCase;

  /// Single debounced entry point safe to call repeatedly on resume / edits / rollover.
  void rescheduleAllDebounced({Duration delay = const Duration(milliseconds: 300)}) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(delay, () async {
      await rescheduleAll();
    });
  }

  /// Master rescheduling orchestrator with concurrency guard.
  /// Guarantees asynchronous scheduling operations never overlap or race against each other.
  Future<void> rescheduleAll() async {
    if (_activeRescheduleCompleter != null) {
      _rerunRescheduleRequested = true;
      await _activeRescheduleCompleter!.future;
      return;
    }

    final completer = Completer<void>();
    _activeRescheduleCompleter = completer;

    try {
      do {
        _rerunRescheduleRequested = false;
        await _performRescheduleAll();
      } while (_rerunRescheduleRequested);
    } finally {
      _activeRescheduleCompleter = null;
      completer.complete();
    }
  }

  Future<void> _performRescheduleAll() async {
    try {
      if (!NotificationService().isInitialized) {
        await NotificationService().init();
      }

      if (!_preferenceService.areNotificationsAllowed()) {
        await _gateway.cancelAll();
        return;
      }

      await reconcileDeliveredHistory();
      await rescheduleSalah();
      await rescheduleZikr();
      await rescheduleReport();

      // Seed initial announcement if none exists
      await _seedInitialAnnouncement();
    } catch (e, st) {
      debugPrint('Error during NotificationScheduler.rescheduleAll: $e\n$st');
    }
  }

  /// Cancels and reschedules the 14-day rolling window for all 5 daily prayers.
  Future<void> rescheduleSalah() async {
    try {
      final isAllowed = _preferenceService.areNotificationsAllowed();
      final isEnabled = _preferenceService.getSalahNotificationEnabled();

      // Clear upcoming Salah IDs (0..14 days) across all 5 prayers (0..4)
      final now = DateTime.now();
      for (int i = 0; i < 15; i++) {
        final d = now.add(Duration(days: i));
        for (int p = 0; p < 5; p++) {
          await _gateway.cancel(NotificationIds.forSalah(d, prayerIndex: p));
        }
      }

      if (!isAllowed || !isEnabled) return;

      // Resolve location
      double? lat;
      double? lng;

      final locationResult = await _locationService.resolve();
      if (locationResult.hasFix) {
        lat = locationResult.latitude;
        lng = locationResult.longitude;
        await _preferenceService.setCachedLocation(lat!, lng!);
      } else {
        final cached = _preferenceService.getCachedLocation();
        if (cached != null) {
          lat = cached.latitude;
          lng = cached.longitude;
        }
      }

      if (lat == null || lng == null) {
        // Default coordinates if no fix is ever acquired: New Delhi, India (sensible default)
        lat = 28.6139;
        lng = 77.2090;
      }

      final menstrualModel = HiveStorageService().getMenstrualCycle();
      final entries = _salahPlanner.planSalahWindow(
        latitude: lat,
        longitude: lng,
        startDate: now,
        currentTime: now,
        menstrualModel: menstrualModel,
        windowDays: 14,
      );

      final canExact = await _permissionService.canScheduleExactNotifications();
      final scheduleMode = canExact
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle;

      for (final entry in entries) {
        final tzDate = tz.TZDateTime.from(entry.prayerTime, tz.local);
        const androidDetails = AndroidNotificationDetails(
          NotificationChannels.salahChannelId,
          NotificationChannels.salahChannelName,
          channelDescription: NotificationChannels.salahChannelDesc,
          importance: Importance.high,
          priority: Priority.high,
          icon: '@drawable/ic_stat_notification',
        );

        await _gateway.zonedSchedule(
          entry.notificationId,
          entry.title,
          entry.body,
          tzDate,
          const NotificationDetails(android: androidDetails),
          androidScheduleMode: scheduleMode,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
          payload: entry.payload.toJson(),
        );
      }
      debugPrint('Scheduled ${entries.length} Salah prayer notifications (5 daily prayers)');
    } catch (e) {
      debugPrint('Error rescheduling Salah notifications: $e');
    }
  }

  /// Cancels and reschedules notifications for Zikr reminders.
  Future<void> rescheduleZikr() async {
    try {
      final isAllowed = _preferenceService.areNotificationsAllowed();
      final isMasterEnabled = _preferenceService.getZikrNotificationEnabled();
      final reminders = await _zikrRepository.getReminders();

      // Cancel all existing pending zikr notifications
      try {
        final pending = await _gateway.pendingNotificationRequests();
        for (final req in pending) {
          if (NotificationIds.isZikrId(req.id)) {
            await _gateway.cancel(req.id);
          }
        }
      } catch (_) {
        // Fallback: cancel known IDs if pending requests query is unsupported
        for (final rem in reminders) {
          final ids = _zikrPlanner.getNotificationIdsForReminder(rem.id);
          for (final id in ids) {
            await _gateway.cancel(id);
          }
        }
      }

      if (!isAllowed || !isMasterEnabled) return;

      final planned = _zikrPlanner.planReminders(reminders);
      final canExact = await _permissionService.canScheduleExactNotifications();
      final scheduleMode = canExact
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle;

      final now = tz.TZDateTime.now(tz.local);

      for (final entry in planned) {
        tz.TZDateTime scheduledDate;
        if (entry.weekday != null) {
          scheduledDate = _nextInstanceOfWeekdayAndTime(
            entry.weekday!,
            entry.hour,
            entry.minute,
            now,
          );
        } else {
          scheduledDate = tz.TZDateTime(
            tz.local,
            now.year,
            now.month,
            now.day,
            entry.hour,
            entry.minute,
          );
          if (scheduledDate.isBefore(now)) {
            scheduledDate = scheduledDate.add(const Duration(days: 1));
          }
        }

        const androidDetails = AndroidNotificationDetails(
          NotificationChannels.zikrChannelId,
          NotificationChannels.zikrChannelName,
          channelDescription: NotificationChannels.zikrChannelDesc,
          importance: Importance.high,
          priority: Priority.high,
          icon: '@drawable/ic_stat_notification',
        );

        final matchComponent = entry.weekday != null
            ? DateTimeComponents.dayOfWeekAndTime
            : DateTimeComponents.time;

        await _gateway.zonedSchedule(
          entry.notificationId,
          entry.title,
          entry.body,
          scheduledDate,
          const NotificationDetails(android: androidDetails),
          androidScheduleMode: scheduleMode,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
          matchDateTimeComponents: matchComponent,
          payload: entry.payload.toJson(),
        );
      }
      debugPrint('Scheduled ${planned.length} Zikr notifications');
    } catch (e) {
      debugPrint('Error rescheduling Zikr notifications: $e');
    }
  }

  /// Calculates the next upcoming occurrence for a specific day of week and time.
  tz.TZDateTime _nextInstanceOfWeekdayAndTime(
    int targetWeekday,
    int hour,
    int minute,
    tz.TZDateTime now,
  ) {
    var scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );

    while (scheduledDate.weekday != targetWeekday || scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }
    return scheduledDate;
  }

  /// Cancels and reschedules the 7-day rolling window for 9:00 PM Daily Progress Report.
  Future<void> rescheduleReport() async {
    try {
      final isAllowed = _preferenceService.areNotificationsAllowed();
      final isEnabled = _preferenceService.getDailyReportNotificationEnabled();
      final now = DateTime.now();

      // Cancel upcoming report notifications (0..7 days)
      for (int i = 0; i < 8; i++) {
        final d = now.add(Duration(days: i));
        await _gateway.cancel(NotificationIds.forReport(d));
      }

      if (!isAllowed || !isEnabled) return;

      // Extract today's live stats
      int prayersCompleted = 0;
      int zikrCount = 0;
      int streak = 0;

      if (_dailyStatsUseCase != null) {
        try {
          final range = ReportDateRange.forPeriod(ReportPeriod.daily, now);
          final statsList = await _dailyStatsUseCase(range);
          if (statsList.isNotEmpty) {
            prayersCompleted = statsList.first.completed;
          }
        } catch (_) {}
      }

      if (_dhikrSummaryUseCase != null) {
        try {
          final summary = await _dhikrSummaryUseCase(
            period: ReportPeriod.daily,
            referenceDate: now,
          );
          zikrCount = summary.todayCount;
        } catch (_) {}
      }

      if (_overallStreakUseCase != null) {
        try {
          final streakResult = await _overallStreakUseCase(referenceDate: now);
          streak = streakResult.currentStreak;
        } catch (_) {}
      }

      final planned = _reportPlanner.planReportWindow(
        startDate: now,
        currentTime: now,
        prayersCompletedToday: prayersCompleted,
        zikrCountToday: zikrCount,
        currentStreak: streak,
        windowDays: 7,
      );

      final canExact = await _permissionService.canScheduleExactNotifications();
      final scheduleMode = canExact
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle;

      for (final entry in planned) {
        final tzDate = tz.TZDateTime.from(entry.scheduledTime, tz.local);
        const androidDetails = AndroidNotificationDetails(
          NotificationChannels.reportChannelId,
          NotificationChannels.reportChannelName,
          channelDescription: NotificationChannels.reportChannelDesc,
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
          icon: '@drawable/ic_stat_notification',
        );

        await _gateway.zonedSchedule(
          entry.notificationId,
          entry.title,
          entry.body,
          tzDate,
          const NotificationDetails(android: androidDetails),
          androidScheduleMode: scheduleMode,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
          payload: entry.payload.toJson(),
        );
      }
      debugPrint('Scheduled ${planned.length} Daily Report notifications');
    } catch (e) {
      debugPrint('Error rescheduling Daily Report notifications: $e');
    }
  }

  /// History Reconciliation:
  /// When scheduled notifications fire in the background on Android, app code doesn't run.
  /// On app launch or resume, reconcile by verifying expected fire times that passed
  /// and inserting them into the Hive notifications history box as unread entries.
  Future<void> reconcileDeliveredHistory() async {
    try {
      if (!_preferenceService.areNotificationsAllowed()) return;
      final now = DateTime.now();
      final existingHistory = await _notificationRepository.getNotifications();
      final existingIds = existingHistory.map((e) => e.id).toSet();

      final newDelivered = <NotificationEntity>[];

      // Check Salah alerts across all 5 prayers from the last 3 days
      final prayerInfo = [
        ('fajr', 'Fajr Prayer Time', "Prayer is better than sleep. It's time for Fajr prayer.", 5),
        ('dhuhr', 'Dhuhr Prayer Time', "Pause your day and remember Allah. It's time for Dhuhr prayer.", 12),
        ('asr', 'Asr Prayer Time', "Guard your prayers strictly. It's time for Asr prayer.", 15),
        ('maghrib', 'Maghrib Prayer Time', "It's time for Maghrib prayer. Strengthen your connection with Allah.", 18),
        ('isha', 'Isha Prayer Time', "End your day in worship. It's time for Isha prayer.", 20),
      ];

      for (int i = 1; i <= 3; i++) {
        final pastDay = now.subtract(Duration(days: i));
        final dateSuffix = '${pastDay.year}${pastDay.month.toString().padLeft(2, '0')}${pastDay.day.toString().padLeft(2, '0')}';
        for (final p in prayerInfo) {
          final idStr = 'salah_${p.$1}_$dateSuffix';
          if (!existingIds.contains(idStr)) {
            newDelivered.add(
              NotificationEntity(
                id: idStr,
                title: p.$2,
                body: p.$3,
                category: NotificationCategory.reminder,
                subtype: NotificationSubtype.salah,
                createdAt: DateTime(pastDay.year, pastDay.month, pastDay.day, p.$4, 30),
                isRead: false,
                route: '/namaz',
              ),
            );
          }
        }
      }

      // Check 9:00 PM Daily Reports from the last 3 days
      for (int i = 1; i <= 3; i++) {
        final pastDay = now.subtract(Duration(days: i));
        final idStr = 'report_daily_${pastDay.year}${pastDay.month.toString().padLeft(2, '0')}${pastDay.day.toString().padLeft(2, '0')}';
        if (!existingIds.contains(idStr)) {
          newDelivered.add(
            NotificationEntity(
              id: idStr,
              title: 'Daily Progress Report',
              body: 'Check how your day went in Amaal Tracker.',
              category: NotificationCategory.reminder,
              subtype: NotificationSubtype.report,
              createdAt: DateTime(pastDay.year, pastDay.month, pastDay.day, 21, 0),
              isRead: false,
              route: '/reports',
            ),
          );
        }
      }

      if (newDelivered.isNotEmpty) {
        await _notificationRepository.saveNotifications(newDelivered);
        debugPrint('Reconciled ${newDelivered.length} past delivered notifications into history');
      }
    } catch (e) {
      debugPrint('Error reconciling notification history: $e');
    }
  }

  Future<void> _seedInitialAnnouncement() async {
    try {
      final existing = await _notificationRepository.getNotifications();
      if (existing.isEmpty) {
        final welcomeAnnouncement = NotificationEntity(
          id: 'welcome_announcement_1',
          title: 'New Announcement',
          body: 'Ramadan Mode is now live! 🌙 Explore new features and special content.',
          category: NotificationCategory.announcement,
          subtype: NotificationSubtype.announcement,
          createdAt: DateTime.now().subtract(const Duration(hours: 4)),
          isRead: false,
          route: '/notifications',
        );

        final updateEntry = NotificationEntity(
          id: 'update_version_1',
          title: 'App Update',
          body: 'A new version of Amaal Tracker is available with performance improvements.',
          category: NotificationCategory.update,
          subtype: NotificationSubtype.update,
          createdAt: DateTime.now().subtract(const Duration(days: 2)),
          isRead: true,
          route: '/settings',
        );

        await _notificationRepository.saveNotifications([
          welcomeAnnouncement,
          updateEntry,
        ]);
      }
    } catch (e) {
      debugPrint('Error seeding initial announcement: $e');
    }
  }
}
