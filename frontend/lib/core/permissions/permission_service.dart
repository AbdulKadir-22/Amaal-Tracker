import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';

enum AppPermissionStatus {
  granted,
  denied,
  permanentlyDenied,
  restricted,
}

abstract class PermissionService {
  Future<AppPermissionStatus> getNotificationStatus();
  Future<AppPermissionStatus> getLocationStatus();
  Future<bool> canScheduleExactNotifications();

  Future<AppPermissionStatus> requestNotificationPermission();
  Future<AppPermissionStatus> requestLocationPermission();
  Future<void> requestExactAlarmPermission();
  Future<bool> openAppSettingsPage();
}

class PermissionServiceImpl implements PermissionService {
  final FlutterLocalNotificationsPlugin _localNotificationsPlugin;

  PermissionServiceImpl({
    FlutterLocalNotificationsPlugin? localNotificationsPlugin,
  }) : _localNotificationsPlugin =
            localNotificationsPlugin ?? FlutterLocalNotificationsPlugin();

  @override
  Future<AppPermissionStatus> getNotificationStatus() async {
    try {
      final status = await Permission.notification.status;
      return _mapStatus(status);
    } catch (e) {
      debugPrint('Error getting notification permission status: $e');
      return AppPermissionStatus.denied;
    }
  }

  @override
  Future<AppPermissionStatus> getLocationStatus() async {
    try {
      final status = await Permission.locationWhenInUse.status;
      return _mapStatus(status);
    } catch (e) {
      debugPrint('Error getting location permission status: $e');
      return AppPermissionStatus.denied;
    }
  }

  @override
  Future<bool> canScheduleExactNotifications() async {
    if (!Platform.isAndroid) return true;
    try {
      final androidImplementation = _localNotificationsPlugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();
      if (androidImplementation == null) return true;
      final canExact =
          await androidImplementation.canScheduleExactNotifications();
      return canExact ?? false;
    } catch (e) {
      debugPrint('Error checking canScheduleExactNotifications: $e');
      return false;
    }
  }

  @override
  Future<AppPermissionStatus> requestNotificationPermission() async {
    try {
      if (Platform.isAndroid) {
        // Also ensure flutter_local_notifications requests Android 13+ prompt
        final androidImpl = _localNotificationsPlugin
            .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin>();
        await androidImpl?.requestNotificationsPermission();
      }
      final status = await Permission.notification.request();
      return _mapStatus(status);
    } catch (e) {
      debugPrint('Error requesting notification permission: $e');
      return AppPermissionStatus.denied;
    }
  }

  @override
  Future<AppPermissionStatus> requestLocationPermission() async {
    try {
      final status = await Permission.locationWhenInUse.request();
      return _mapStatus(status);
    } catch (e) {
      debugPrint('Error requesting location permission: $e');
      return AppPermissionStatus.denied;
    }
  }

  @override
  Future<void> requestExactAlarmPermission() async {
    if (!Platform.isAndroid) return;
    try {
      final androidImpl = _localNotificationsPlugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();
      await androidImpl?.requestExactAlarmsPermission();
    } catch (e) {
      debugPrint('Error requesting exact alarm permission: $e');
      await openAppSettings();
    }
  }

  @override
  Future<bool> openAppSettingsPage() async {
    try {
      return await openAppSettings();
    } catch (e) {
      debugPrint('Error opening app settings: $e');
      return false;
    }
  }

  AppPermissionStatus _mapStatus(PermissionStatus status) {
    switch (status) {
      case PermissionStatus.granted:
      case PermissionStatus.limited:
        return AppPermissionStatus.granted;
      case PermissionStatus.permanentlyDenied:
        return AppPermissionStatus.permanentlyDenied;
      case PermissionStatus.restricted:
        return AppPermissionStatus.restricted;
      case PermissionStatus.denied:
      default:
        return AppPermissionStatus.denied;
    }
  }
}
