import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/providers.dart';
import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../constants/assets/image_assets.dart';

class PermissionOnboardingScreen extends ConsumerStatefulWidget {
  const PermissionOnboardingScreen({super.key});

  @override
  ConsumerState<PermissionOnboardingScreen> createState() =>
      _PermissionOnboardingScreenState();
}

class _PermissionOnboardingScreenState
    extends ConsumerState<PermissionOnboardingScreen> {
  bool _isProcessing = false;

  Future<void> _handleEnablePermissions() async {
    setState(() => _isProcessing = true);
    final permissions = ref.read(permissionServiceProvider);
    final prefs = ref.read(preferenceServiceProvider);
    final scheduler = ref.read(notificationSchedulerProvider);

    try {
      // 1. Request notification permission (Android 13+ POST_NOTIFICATIONS)
      await permissions.requestNotificationPermission();

      // 2. Request location permission (when-in-use for accurate Maghrib)
      await permissions.requestLocationPermission();

      // Mark onboarding as completed
      await prefs.setPermissionOnboardingCompleted(true);

      // Trigger initial scheduling with updated permissions & location
      await scheduler.rescheduleAll();

      if (mounted) {
        context.go(RouteNames.homePath);
      }
    } catch (_) {
      await prefs.setPermissionOnboardingCompleted(true);
      if (mounted) {
        context.go(RouteNames.homePath);
      }
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  Future<void> _handleNotNow() async {
    final prefs = ref.read(preferenceServiceProvider);
    await prefs.setPermissionOnboardingCompleted(true);
    if (mounted) {
      context.go(RouteNames.homePath);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryDark,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Background Islamic Art
          Positioned.fill(
            child: Image.asset(
              ImageAssets.splashBg,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Container(color: AppColors.primaryDark),
            ),
          ),
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0x88011C13),
                    Color(0xBB011C13),
                    Color(0xF0011C13),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
              child: Column(
                children: [
                  const Spacer(flex: 1),

                  // Header Crescent Icon
                  Container(
                    width: 76,
                    height: 76,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.primaryMedium,
                      border: Border.all(
                        color: AppColors.accentGold.withValues(alpha: 0.4),
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.goldGlow.withValues(alpha: 0.2),
                          blurRadius: 20,
                          spreadRadius: 4,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.notifications_active_rounded,
                      color: AppColors.accentGold,
                      size: 38,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Title
                  const Text(
                    'Stay Connected to Your Worship',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'PlayfairDisplay',
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'To deliver accurate prayer times, dhikr reminders, and your daily progress report, Amaal Tracker needs notifications and location access.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      color: Color(0xFFD1FAE5),
                      height: 1.45,
                    ),
                  ),

                  const Spacer(flex: 1),

                  // Feature cards explaining the two permissions
                  _buildExplanationCard(
                    icon: Icons.access_time_filled_rounded,
                    title: 'Prayer & Dhikr Alerts',
                    description:
                        'Receive reminders right when Maghrib enters and at your scheduled dhikr times.',
                  ),
                  const SizedBox(height: 12),
                  _buildExplanationCard(
                    icon: Icons.location_on_rounded,
                    title: 'Accurate Prayer Calculation',
                    description:
                        'Device coordinates ensure Maghrib times match your exact city.',
                  ),

                  const Spacer(flex: 2),

                  // Primary Button
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _isProcessing ? null : _handleEnablePermissions,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.accentGold,
                        foregroundColor: AppColors.primaryDark,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 0,
                      ),
                      child: _isProcessing
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: AppColors.primaryDark,
                              ),
                            )
                          : const Text(
                              'Enable Permissions',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // "Not now" button
                  TextButton(
                    onPressed: _isProcessing ? null : _handleNotNow,
                    child: const Text(
                      'Not now',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFFA0B2A6),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExplanationCard({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.12),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.primaryMedium,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppColors.accentGold, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFFC7D2FE),
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
