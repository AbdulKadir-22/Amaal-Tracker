import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/providers.dart';
import '../../../../app/localization/app_strings_localized.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/permissions/permission_service.dart';
import '../providers/notification_settings_provider.dart';
import '../widgets/permission_status_banner.dart';

class NotificationSettingsScreen extends ConsumerWidget {
  const NotificationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(notificationSettingsProvider);
    final notifier = ref.read(notificationSettingsProvider.notifier);
    final currentLanguage = ref.watch(languageProvider);
    final localized = LocalizedStrings.of(currentLanguage);

    final isMasterOff = state.masterDisabled; // true when "Receive no notifications" is ON

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.onSurfaceStrong),
          onPressed: () => context.pop(),
        ),
        title: const Text(
          'Notification Settings',
          style: TextStyle(
            color: AppColors.onSurfaceStrong,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        centerTitle: true,
      ),
      body: state.isLoading
          ? const Center(
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: AppColors.emeraldDeep,
              ),
            )
          : ListView(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
              physics: const BouncingScrollPhysics(),
              children: [
                // 1. Permission status banner (shown only when action needed)
                if (state.notificationPermission != AppPermissionStatus.granted)
                  PermissionStatusBanner(
                    title: 'Notification Permission Needed',
                    message:
                        'Allow notifications in system settings so prayer times and dhikr alerts can reach you.',
                    onAction: () => notifier.requestNotificationPermission(),
                  ),

                // 2. Prominent Master Toggle Card: "Receive no notifications"
                _buildMasterToggleCard(
                  context: context,
                  isMasterMuted: isMasterOff,
                  localized: localized,
                  onChanged: (val) => notifier.toggleReceiveNoNotifications(val),
                ),

                const SizedBox(height: 22),

                // 3. Category Sections (disabled/greyed out when master is ON)
                _buildCategorySections(
                  context: context,
                  state: state,
                  notifier: notifier,
                  isMasterMuted: isMasterOff,
                  localized: localized,
                ),

                const SizedBox(height: 24),

                // 4. Device Permissions Section
                _buildSectionTitle('DEVICE PERMISSIONS'),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.02),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      _buildPermissionRow(
                        icon: Icons.notifications_active_outlined,
                        title: 'Notification Permission',
                        subtitle: state.notificationPermission == AppPermissionStatus.granted
                            ? 'Granted'
                            : 'Denied or Restricted',
                        isGranted: state.notificationPermission == AppPermissionStatus.granted,
                        onAction: () => notifier.requestNotificationPermission(),
                      ),
                      const Divider(height: 1, indent: 64),
                      _buildPermissionRow(
                        icon: Icons.location_on_outlined,
                        title: 'Location Permission',
                        subtitle: state.locationPermission == AppPermissionStatus.granted
                            ? 'Granted (Accurate Salah calculation)'
                            : 'Denied (Using cached/fallback coordinates)',
                        isGranted: state.locationPermission == AppPermissionStatus.granted,
                        onAction: () => notifier.requestLocationPermission(),
                      ),
                      const Divider(height: 1, indent: 64),
                      _buildPermissionRow(
                        icon: Icons.alarm_rounded,
                        title: 'Exact Alarms',
                        subtitle: state.canScheduleExact
                            ? 'Enabled (Exact delivery on Android 12+)'
                            : 'Standard mode (May drift by a few minutes)',
                        isGranted: state.canScheduleExact,
                        onAction: () => notifier.requestExactAlarmPermission(),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // 5. Background Delivery Guidance
                _buildSectionTitle('BACKGROUND DELIVERY'),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFFBEB),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFFDE68A)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: const [
                          Icon(Icons.battery_alert_rounded, color: Color(0xFFD97706), size: 20),
                          SizedBox(width: 8),
                          Text(
                            'Aggressive Battery Savers',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF92400E),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'On devices from Xiaomi, Oppo, Vivo, or Samsung, background battery restrictions may delay prayer and dhikr alerts. Allow background activity in App Settings for guaranteed timely delivery.',
                        style: TextStyle(fontSize: 12, color: Color(0xFF78350F), height: 1.4),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton.icon(
                        onPressed: () => notifier.openSettings(),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFD97706),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        ),
                        icon: const Icon(Icons.settings_outlined, size: 16),
                        label: const Text(
                          'Open App Settings',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
              ],
            ),
    );
  }

  Widget _buildMasterToggleCard({
    required BuildContext context,
    required bool isMasterMuted,
    required LocalizedStrings localized,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: isMasterMuted ? const Color(0xFFFEF2F2) : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isMasterMuted ? const Color(0xFFFCA5A5) : const Color(0xFFE2E8F0),
          width: isMasterMuted ? 1.5 : 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isMasterMuted ? 0.04 : 0.02),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: isMasterMuted
                    ? const Color(0xFFEF4444).withValues(alpha: 0.12)
                    : AppColors.emeraldDeep.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                isMasterMuted
                    ? Icons.notifications_off_rounded
                    : Icons.notifications_active_rounded,
                color: isMasterMuted ? const Color(0xFFDC2626) : AppColors.emeraldDeep,
                size: 24,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    localized.receiveNoNotifications,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: isMasterMuted ? const Color(0xFFB91C1C) : AppColors.onSurfaceStrong,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    localized.receiveNoNotificationsSubtitle,
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.35,
                      color: isMasterMuted
                          ? const Color(0xFF991B1B)
                          : const Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Semantics(
              label: localized.receiveNoNotifications,
              child: Switch.adaptive(
                value: isMasterMuted,
                onChanged: onChanged,
                activeThumbColor: const Color(0xFFDC2626),
                activeTrackColor: const Color(0xFFFCA5A5),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategorySections({
    required BuildContext context,
    required NotificationSettingsState state,
    required NotificationSettingsNotifier notifier,
    required bool isMasterMuted,
    required LocalizedStrings localized,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildSectionTitle('NOTIFICATION ALERTS'),
            if (isMasterMuted)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEE2E2),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  'PAUSED',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFFDC2626),
                    letterSpacing: 0.5,
                  ),
                ),
              ),
          ],
        ),
        if (isMasterMuted)
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8),
            child: Text(
              localized.masterToggleDisabledHint,
              style: const TextStyle(
                fontSize: 12,
                fontStyle: FontStyle.italic,
                color: Color(0xFFDC2626),
              ),
            ),
          ),
        AnimatedOpacity(
          duration: const Duration(milliseconds: 200),
          opacity: isMasterMuted ? 0.45 : 1.0,
          child: IgnorePointer(
            ignoring: isMasterMuted,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE2E8F0)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.02),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                children: [
                  _buildCategorySwitchTile(
                    icon: Icons.mosque_outlined,
                    iconColor: const Color(0xFF047857),
                    iconBgColor: const Color(0xFFD1FAE5),
                    title: 'Daily Prayer Reminders (Salah)',
                    subtitle:
                        'Accurate computed times for all 5 daily prayers (Fajr, Dhuhr, Asr, Maghrib, Isha)',
                    value: state.salahEnabled,
                    onChanged: (val) => notifier.toggleSalah(val),
                  ),
                  const Divider(height: 1, indent: 64),
                  _buildCategorySwitchTile(
                    icon: Icons.fingerprint_rounded,
                    iconColor: const Color(0xFFB45309),
                    iconBgColor: const Color(0xFFFEF3C7),
                    title: 'Dhikr Reminders',
                    subtitle: 'Configured daily and weekly remembrance reminders',
                    value: state.zikrEnabled,
                    onChanged: (val) => notifier.toggleZikr(val),
                  ),
                  const Divider(height: 1, indent: 64),
                  _buildCategorySwitchTile(
                    icon: Icons.star_outline_rounded,
                    iconColor: const Color(0xFF0369A1),
                    iconBgColor: const Color(0xFFE0F2FE),
                    title: 'Daily Progress Report',
                    subtitle: 'Fires at 9:00 PM local time summarizing prayers & streak',
                    value: state.dailyReportEnabled,
                    onChanged: (val) => notifier.toggleDailyReport(val),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCategorySwitchTile({
    required IconData icon,
    required Color iconColor,
    required Color iconBgColor,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: iconBgColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.onSurfaceStrong,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF64748B),
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            child: Switch.adaptive(
              value: value,
              onChanged: onChanged,
              activeThumbColor: AppColors.emeraldDeep,
              activeTrackColor: AppColors.emeraldDeep.withValues(alpha: 0.35),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w800,
          color: Color(0xFF64748B),
          letterSpacing: 0.8,
        ),
      ),
    );
  }

  Widget _buildPermissionRow({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool isGranted,
    required VoidCallback onAction,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: isGranted ? const Color(0xFFD1FAE5) : const Color(0xFFFEE2E2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              color: isGranted ? const Color(0xFF047857) : const Color(0xFFDC2626),
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 11,
                    color: isGranted ? const Color(0xFF059669) : const Color(0xFFDC2626),
                  ),
                ),
              ],
            ),
          ),
          if (!isGranted)
            TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(
                backgroundColor: AppColors.primaryDark,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: const Text(
                'Enable',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.white),
              ),
            ),
        ],
      ),
    );
  }
}
