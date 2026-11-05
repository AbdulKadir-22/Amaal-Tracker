import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import 'notification_channels.dart';
import 'notification_gateway.dart';
import 'notification_payload.dart';

/// Top-level background tap handler required by flutter_local_notifications.
@pragma('vm:entry-point')
void notificationTapBackground(NotificationResponse notificationResponse) {
  debugPrint('Background notification tapped: ${notificationResponse.payload}');
}

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  late final NotificationGateway _gateway =
      FlutterLocalNotificationsGateway(_notificationsPlugin);

  NotificationGateway get gateway => _gateway;
  FlutterLocalNotificationsPlugin get plugin => _notificationsPlugin;

  bool _isInitialized = false;
  bool get isInitialized => _isInitialized;

  /// Callback registered to navigate when notification is tapped.
  void Function(NotificationPayload payload)? onNotificationTapped;

  Future<void> init({bool requestPermissionImmediately = false}) async {
    if (_isInitialized) return;

    try {
      tz.initializeTimeZones();
      await _configureLocalTimeZone();

      const androidSettings =
          AndroidInitializationSettings('@drawable/ic_stat_notification');
      const iosSettings = DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      );

      const initSettings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      );

      await _notificationsPlugin.initialize(
        initSettings,
        onDidReceiveNotificationResponse: (NotificationResponse details) {
          final payload = NotificationPayload.fromJson(details.payload);
          onNotificationTapped?.call(payload);
        },
        onDidReceiveBackgroundNotificationResponse: notificationTapBackground,
      );

      // Create Android Notification Channels
      if (Platform.isAndroid) {
        final androidImpl = _notificationsPlugin
            .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin>();

        await androidImpl?.createNotificationChannel(
          const AndroidNotificationChannel(
            NotificationChannels.salahChannelId,
            NotificationChannels.salahChannelName,
            description: NotificationChannels.salahChannelDesc,
            importance: Importance.high,
            playSound: true,
            enableVibration: true,
          ),
        );

        await androidImpl?.createNotificationChannel(
          const AndroidNotificationChannel(
            NotificationChannels.zikrChannelId,
            NotificationChannels.zikrChannelName,
            description: NotificationChannels.zikrChannelDesc,
            importance: Importance.high,
            playSound: true,
            enableVibration: true,
          ),
        );

        await androidImpl?.createNotificationChannel(
          const AndroidNotificationChannel(
            NotificationChannels.reportChannelId,
            NotificationChannels.reportChannelName,
            description: NotificationChannels.reportChannelDesc,
            importance: Importance.defaultImportance,
            playSound: true,
            enableVibration: false,
          ),
        );

        if (requestPermissionImmediately) {
          await androidImpl?.requestNotificationsPermission();
        }
      }

      _isInitialized = true;
      debugPrint('NotificationService initialized successfully with channels');
    } catch (e) {
      debugPrint('Error initializing NotificationService: $e');
    }
  }

  /// Configures local timezone using device's actual timezone string.
  Future<void> _configureLocalTimeZone() async {
    try {
      final timezoneInfo = await FlutterTimezone.getLocalTimezone();
      final String timeZoneName = timezoneInfo.identifier;
      tz.setLocalLocation(tz.getLocation(timeZoneName));
    } catch (e) {
      debugPrint('Could not set local timezone via flutter_timezone: $e');
      // Fallback: stay with tz.local
    }
  }

  /// Check if the app was launched by tapping a notification from terminated state.
  Future<NotificationPayload?> getLaunchNotificationPayload() async {
    try {
      final details =
          await _notificationsPlugin.getNotificationAppLaunchDetails();
      if (details != null && details.didNotificationLaunchApp) {
        final response = details.notificationResponse;
        if (response != null && response.payload != null) {
          return NotificationPayload.fromJson(response.payload);
        }
      }
    } catch (e) {
      debugPrint('Error reading getNotificationAppLaunchDetails: $e');
    }
    return null;
  }

  /// Sends an immediate test notification for QA verification.
  Future<void> showTestNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      NotificationChannels.zikrChannelId,
      NotificationChannels.zikrChannelName,
      channelDescription: NotificationChannels.zikrChannelDesc,
      importance: Importance.high,
      priority: Priority.high,
      icon: '@drawable/ic_stat_notification',
    );
    const details = NotificationDetails(android: androidDetails);
    await _gateway.show(id, title, body, notificationDetails: details, payload: payload);
  }

  Future<void> cancelNotification(int id) async {
    try {
      await _gateway.cancel(id);
    } catch (e) {
      debugPrint('Error cancelling notification $id: $e');
    }
  }

  Future<void> cancelAll() async {
    try {
      await _gateway.cancelAll();
    } catch (e) {
      debugPrint('Error cancelling all notifications: $e');
    }
  }

  Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    try {
      return await _gateway.pendingNotificationRequests();
    } catch (e) {
      debugPrint('Error getting pending notifications: $e');
      return [];
    }
  }
}
