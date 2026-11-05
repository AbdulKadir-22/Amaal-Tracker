import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/notifications/notification_ids.dart';
import '../../../../core/notifications/notification_service.dart';
import '../../../../core/permissions/permission_service.dart';
import '../providers/notification_settings_provider.dart';

class NotificationSettingsScreen extends ConsumerWidget {
  const NotificationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(notificationSettingsProvider);
    final notifier = ref.read(notificationSettingsProvider.notifier);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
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
      body: ListView(
        padding: const EdgeInsets.all(18),
        physics: const BouncingScrollPhysics(),
        children: [
          // Section: Alert Categories
          _buildSectionTitle('NOTIFICATION ALERTS'),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              children: [
                SwitchListTile.adaptive(
                  value: state.salahEnabled,
                  onChanged: (val) => notifier.toggleSalah(val),
                  activeThumbColor: AppColors.primaryLight,
                  title: const Text(
                    'Daily Prayer Reminders',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                  subtitle: const Text(
                    'Accurate computed times for all 5 daily prayers (Fajr, Dhuhr, Asr, Maghrib, Isha)',
                    style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                  ),
                  secondary: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFD1FAE5),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.mosque_outlined, color: Color(0xFF047857), size: 22),
                  ),
                ),
                const Divider(height: 1, indent: 64),
                SwitchListTile.adaptive(
                  value: state.zikrEnabled,
                  onChanged: (val) => notifier.toggleZikr(val),
                  activeThumbColor: AppColors.primaryLight,
                  title: const Text(
                    'Dhikr Reminders',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                  subtitle: const Text(
                    'Configured daily and weekly remembrance reminders',
                    style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                  ),
                  secondary: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEF3C7),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.fingerprint_rounded, color: Color(0xFFB45309), size: 22),
                  ),
                ),
                const Divider(height: 1, indent: 64),
                SwitchListTile.adaptive(
                  value: state.dailyReportEnabled,
                  onChanged: (val) => notifier.toggleDailyReport(val),
                  activeThumbColor: AppColors.primaryLight,
                  title: const Text(
                    'Daily Progress Report',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                  subtitle: const Text(
                    'Fires at 9:00 PM local time summarizing prayers & streak',
                    style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                  ),
                  secondary: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE0F2FE),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.star_outline_rounded, color: Color(0xFF0369A1), size: 22),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Section: Device Permissions Status
          _buildSectionTitle('DEVICE PERMISSIONS'),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE2E8F0)),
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
                      ? 'Granted (Accurate Maghrib)'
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

          // Section: OEM Battery Saver Advice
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
                const SizedBox(height: 10),
                ElevatedButton.icon(
                  onPressed: () => notifier.openSettings(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFD97706),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  ),
                  icon: const Icon(Icons.settings_outlined, size: 16),
                  label: const Text('Open App Settings', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // QA Test Notification Button
          _buildSectionTitle('DIAGNOSTICS & QA'),
          OutlinedButton.icon(
            onPressed: () async {
              await NotificationService().showTestNotification(
                id: NotificationIds.testNotificationId,
                title: 'Test Notification',
                body: 'Amaal Tracker notification engine is operational! 🌙',
                payload: '{"type":"system","route":"/notifications"}',
              );
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Test notification sent! Check your notification shade.'),
                    backgroundColor: Color(0xFF0E6343),
                  ),
                );
              }
            },
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              side: const BorderSide(color: Color(0xFF0E6343)),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            icon: const Icon(Icons.notifications_active_outlined, color: Color(0xFF0E6343)),
            label: const Text(
              'Send Test Notification Now',
              style: TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF0E6343)),
            ),
          ),
          const SizedBox(height: 24),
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
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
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
