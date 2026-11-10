import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/di/providers.dart';
import '../../../../core/notifications/notification_scheduler.dart';
import '../../../../core/permissions/permission_service.dart';
import '../../../../core/storage/preference_service.dart';

class NotificationSettingsState {
  final bool masterDisabled;
  final bool salahEnabled;
  final bool zikrEnabled;
  final bool dailyReportEnabled;
  final AppPermissionStatus notificationPermission;
  final AppPermissionStatus locationPermission;
  final bool canScheduleExact;
  final bool isLoading;

  // Backward compatible alias
  bool get maghribEnabled => salahEnabled;
  bool get areNotificationsAllowed => !masterDisabled;

  const NotificationSettingsState({
    this.masterDisabled = false,
    this.salahEnabled = true,
    this.zikrEnabled = true,
    this.dailyReportEnabled = true,
    this.notificationPermission = AppPermissionStatus.denied,
    this.locationPermission = AppPermissionStatus.denied,
    this.canScheduleExact = false,
    this.isLoading = false,
  });

  NotificationSettingsState copyWith({
    bool? masterDisabled,
    bool? salahEnabled,
    bool? maghribEnabled,
    bool? zikrEnabled,
    bool? dailyReportEnabled,
    AppPermissionStatus? notificationPermission,
    AppPermissionStatus? locationPermission,
    bool? canScheduleExact,
    bool? isLoading,
  }) {
    return NotificationSettingsState(
      masterDisabled: masterDisabled ?? this.masterDisabled,
      salahEnabled: salahEnabled ?? maghribEnabled ?? this.salahEnabled,
      zikrEnabled: zikrEnabled ?? this.zikrEnabled,
      dailyReportEnabled: dailyReportEnabled ?? this.dailyReportEnabled,
      notificationPermission:
          notificationPermission ?? this.notificationPermission,
      locationPermission: locationPermission ?? this.locationPermission,
      canScheduleExact: canScheduleExact ?? this.canScheduleExact,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class NotificationSettingsNotifier
    extends StateNotifier<NotificationSettingsState> {
  final PreferenceService _preferenceService;
  final PermissionService _permissionService;
  final NotificationScheduler _scheduler;

  NotificationSettingsNotifier({
    required PreferenceService preferenceService,
    required PermissionService permissionService,
    required NotificationScheduler scheduler,
  })  : _preferenceService = preferenceService,
        _permissionService = permissionService,
        _scheduler = scheduler,
        super(const NotificationSettingsState()) {
    loadSettings();
  }

  Future<void> loadSettings() async {
    state = state.copyWith(isLoading: true);
    final masterDisabled = _preferenceService.getMasterNotificationsDisabled();
    final salah = _preferenceService.getSalahNotificationEnabled();
    final zikr = _preferenceService.getZikrNotificationEnabled();
    final report = _preferenceService.getDailyReportNotificationEnabled();

    final notifStatus = await _permissionService.getNotificationStatus();
    final locStatus = await _permissionService.getLocationStatus();
    final exact = await _permissionService.canScheduleExactNotifications();

    state = state.copyWith(
      masterDisabled: masterDisabled,
      salahEnabled: salah,
      zikrEnabled: zikr,
      dailyReportEnabled: report,
      notificationPermission: notifStatus,
      locationPermission: locStatus,
      canScheduleExact: exact,
      isLoading: false,
    );
  }

  Future<void> toggleReceiveNoNotifications(bool receiveNoNotifications) async {
    state = state.copyWith(masterDisabled: receiveNoNotifications);
    await _preferenceService.setMasterNotificationsDisabled(receiveNoNotifications);
    await _scheduler.rescheduleAll();
  }

  Future<void> toggleSalah(bool value) async {
    state = state.copyWith(salahEnabled: value);
    await _preferenceService.setSalahNotificationEnabled(value);
    _scheduler.rescheduleSalah();
  }

  Future<void> toggleMaghrib(bool value) => toggleSalah(value);

  Future<void> toggleZikr(bool value) async {
    state = state.copyWith(zikrEnabled: value);
    await _preferenceService.setZikrNotificationEnabled(value);
    _scheduler.rescheduleZikr();
  }

  Future<void> toggleDailyReport(bool value) async {
    state = state.copyWith(dailyReportEnabled: value);
    await _preferenceService.setDailyReportNotificationEnabled(value);
    _scheduler.rescheduleReport();
  }

  Future<void> requestNotificationPermission() async {
    final status = await _permissionService.requestNotificationPermission();
    state = state.copyWith(notificationPermission: status);
    if (status == AppPermissionStatus.granted) {
      _scheduler.rescheduleAll();
    }
  }

  Future<void> requestLocationPermission() async {
    final status = await _permissionService.requestLocationPermission();
    state = state.copyWith(locationPermission: status);
    if (status == AppPermissionStatus.granted) {
      _scheduler.rescheduleSalah();
    }
  }

  Future<void> requestExactAlarmPermission() async {
    await _permissionService.requestExactAlarmPermission();
    final canExact = await _permissionService.canScheduleExactNotifications();
    state = state.copyWith(canScheduleExact: canExact);
  }

  Future<void> openSettings() async {
    await _permissionService.openAppSettingsPage();
  }
}

final notificationSettingsProvider = StateNotifierProvider<
    NotificationSettingsNotifier, NotificationSettingsState>((ref) {
  final prefs = ref.watch(preferenceServiceProvider);
  final permissions = ref.watch(permissionServiceProvider);
  final scheduler = ref.watch(notificationSchedulerProvider);
  return NotificationSettingsNotifier(
    preferenceService: prefs,
    permissionService: permissions,
    scheduler: scheduler,
  );
});
