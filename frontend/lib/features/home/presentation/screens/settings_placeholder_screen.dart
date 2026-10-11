import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/di/providers.dart';
import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../auth/presentation/providers/auth_state_provider.dart';
import '../widgets/home_background.dart';

class SettingsPlaceholderScreen extends ConsumerWidget {
  const SettingsPlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: HomeBackground(
        mode: HomeBackgroundMode.defaultMode,
        isScrollable: false,
        child: SafeArea(
          child: Column(
            children: [
              // ── Header Bar ──
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16.0,
                  vertical: 12.0,
                ),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => context.pop(),
                      child: Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.12),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.2),
                            width: 1,
                          ),
                        ),
                        child: const Icon(
                          Icons.arrow_back_rounded,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    const Text(
                      'Settings',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 8.0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── Profile Personal Details Group ──
                      const Text(
                        'Personal Details',
                        style: TextStyle(
                          color: AppColors.onSurfaceMuted,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 10),

                      Consumer(
                        builder: (context, ref, child) {
                          final authState = ref.watch(
                            authStateNotifierProvider,
                          );
                          String name = 'User';
                          String email = 'Not logged in';
                          String gender = 'Not set';

                          if (authState is AuthAuthenticated) {
                            name = authState.user.name.isNotEmpty
                                ? authState.user.name
                                : 'User';
                            email = authState.user.email.isNotEmpty
                                ? authState.user.email
                                : 'No email';
                            if (authState.user.gender != null) {
                              gender = authState.user.gender!.value == 'female'
                                  ? 'Female'
                                  : 'Male';
                            }
                          }

                          return Container(
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: AppColors.surfaceBorder,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.03),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Column(
                              children: [
                                ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor: AppColors.emeraldDeep
                                        .withValues(alpha: 0.15),
                                    child: const Icon(
                                      Icons.person_rounded,
                                      color: AppColors.emeraldDeep,
                                      size: 20,
                                    ),
                                  ),
                                  title: const Text(
                                    'Full Name',
                                    style: TextStyle(
                                      color: AppColors.onSurfaceMuted,
                                      fontSize: 12,
                                    ),
                                  ),
                                  subtitle: Text(
                                    name,
                                    style: const TextStyle(
                                      color: AppColors.onSurfaceStrong,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                const Divider(
                                  height: 1,
                                  color: AppColors.surfaceDivider,
                                ),
                                ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor: AppColors.emeraldDeep
                                        .withValues(alpha: 0.15),
                                    child: const Icon(
                                      Icons.email_rounded,
                                      color: AppColors.emeraldDeep,
                                      size: 20,
                                    ),
                                  ),
                                  title: const Text(
                                    'Logged-in Email',
                                    style: TextStyle(
                                      color: AppColors.onSurfaceMuted,
                                      fontSize: 12,
                                    ),
                                  ),
                                  subtitle: Text(
                                    email,
                                    style: const TextStyle(
                                      color: AppColors.onSurfaceStrong,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                const Divider(
                                  height: 1,
                                  color: AppColors.surfaceDivider,
                                ),
                                ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor: AppColors.emeraldDeep
                                        .withValues(alpha: 0.15),
                                    child: Icon(
                                      gender == 'Male'
                                          ? Icons.male_rounded
                                          : (gender == 'Female'
                                                ? Icons.female_rounded
                                                : Icons.transgender_rounded),
                                      color: AppColors.emeraldDeep,
                                      size: 20,
                                    ),
                                  ),
                                  title: const Text(
                                    'Gender',
                                    style: TextStyle(
                                      color: AppColors.onSurfaceMuted,
                                      fontSize: 12,
                                    ),
                                  ),
                                  subtitle: Text(
                                    gender,
                                    style: const TextStyle(
                                      color: AppColors.onSurfaceStrong,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),

                      const SizedBox(height: 24),

                      // ── Reminders & Notifications Group ──
                      const Text(
                        'Reminders & Notifications',
                        style: TextStyle(
                          color: AppColors.onSurfaceMuted,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 10),

                      Container(
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.surfaceBorder),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.03),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            ListTile(
                              leading: Container(
                                width: 40,
                                height: 40,
                                decoration: const BoxDecoration(
                                  color: AppColors.surfaceMuted,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.notifications_active_rounded,
                                  color: AppColors.emeraldDeep,
                                  size: 20,
                                ),
                              ),
                              title: const Text(
                                'Dhikr Reminders',
                                style: TextStyle(
                                  color: AppColors.onSurfaceStrong,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              subtitle: const Text(
                                'Manage daily dhikr reminder times & notifications',
                                style: TextStyle(
                                  color: AppColors.onSurfaceMuted,
                                  fontSize: 12,
                                ),
                              ),
                              trailing: const Icon(
                                Icons.chevron_right_rounded,
                                color: AppColors.onSurfaceMuted,
                              ),
                              onTap: () =>
                                  context.push(RouteNames.zikrRemindersPath),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      // ── General Preferences ──
                      const Text(
                        'General Preferences',
                        style: TextStyle(
                          color: AppColors.onSurfaceMuted,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 10),

                      Container(
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.surfaceBorder),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.03),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            const ListTile(
                              leading: CircleAvatar(
                                backgroundColor: AppColors.surfaceMuted,
                                child: Icon(
                                  Icons.language_rounded,
                                  color: AppColors.emeraldDeep,
                                  size: 20,
                                ),
                              ),
                              title: Text(
                                'App Language',
                                style: TextStyle(
                                  color: AppColors.onSurfaceStrong,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              subtitle: Text(
                                'English',
                                style: TextStyle(
                                  color: AppColors.onSurfaceMuted,
                                  fontSize: 12,
                                ),
                              ),
                              trailing: Icon(
                                Icons.chevron_right_rounded,
                                color: AppColors.onSurfaceMuted,
                              ),
                            ),
                            const Divider(
                              height: 1,
                              color: AppColors.surfaceDivider,
                            ),
                            const ListTile(
                              leading: CircleAvatar(
                                backgroundColor: AppColors.surfaceMuted,
                                child: Icon(
                                  Icons.person_outline_rounded,
                                  color: AppColors.emeraldDeep,
                                  size: 20,
                                ),
                              ),
                              title: Text(
                                'Account & Profile',
                                style: TextStyle(
                                  color: AppColors.onSurfaceStrong,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              subtitle: Text(
                                'Profile details & settings',
                                style: TextStyle(
                                  color: AppColors.onSurfaceMuted,
                                  fontSize: 12,
                                ),
                              ),
                              trailing: Icon(
                                Icons.chevron_right_rounded,
                                color: AppColors.onSurfaceMuted,
                              ),
                            ),
                            const Divider(
                              height: 1,
                              color: AppColors.surfaceDivider,
                            ),
                            ListTile(
                              leading: const CircleAvatar(
                                backgroundColor: Color(0x33FF6B6B),
                                child: Icon(
                                  Icons.logout_rounded,
                                  color: Color(0xFFFF6B6B),
                                  size: 20,
                                ),
                              ),
                              title: const Text(
                                'Log Out',
                                style: TextStyle(
                                  color: Color(0xFFFF6B6B),
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              subtitle: const Text(
                                'Clear session and return to welcome screen',
                                style: TextStyle(
                                  color: AppColors.onSurfaceMuted,
                                  fontSize: 12,
                                ),
                              ),
                              onTap: () async {
                                await ref
                                    .read(authStateNotifierProvider.notifier)
                                    .logout();
                                if (context.mounted) {
                                  context.go(RouteNames.welcomePath);
                                }
                              },
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 100),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
