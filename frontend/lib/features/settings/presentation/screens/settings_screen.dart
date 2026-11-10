import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../app/di/providers.dart';
import '../../../../app/localization/app_strings_localized.dart';
import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../constants/enums/app_language.dart';
import '../../../../constants/enums/gender.dart';
import '../../../../core/widgets/module_background.dart';
import '../../../auth/presentation/providers/auth_state_provider.dart';
import '../../../home/presentation/providers/home_state_provider.dart';
import '../../../home/presentation/widgets/home_background.dart';
import '../widgets/settings_card_item.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  static const String _privacyUrl = 'https://amaal-tracker.neargrab.in/privacy';
  static const String _supportUrl = 'https://amaal-tracker.neargrab.in/support';

  Future<void> _launchUrl(BuildContext context, String urlString) async {
    final uri = Uri.parse(urlString);
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not open $urlString'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not open link: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  void _showAboutSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.surfaceBorder,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: AppColors.emeraldDeep.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.info_outline_rounded,
                  color: AppColors.emeraldDeep,
                  size: 28,
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Amaal Tracker',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppColors.onSurfaceStrong,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Version 1.0.0 (Build 1)',
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.onSurfaceMuted,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Amaal Tracker is designed to help you organize, monitor, and stay consistent with your daily Islamic spiritual habits, prayers, duas, and quran recitation.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.5,
                  color: AppColors.onSurfaceSecondary,
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(ctx),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.emeraldDeep,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: const Text(
                    'Close',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showLanguageDialog(
    BuildContext context,
    WidgetRef ref,
    AppLanguage currentLanguage,
  ) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          backgroundColor: AppColors.surface,
          title: Row(
            children: const [
              Icon(Icons.language_rounded, color: AppColors.emeraldDeep, size: 22),
              SizedBox(width: 8),
              Text(
                'Select App Language',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.onSurfaceStrong,
                ),
              ),
            ],
          ),
          contentPadding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: AppLanguage.values.map((lang) {
              final isSelected = currentLanguage == lang;
              return Padding(
                padding: const EdgeInsets.only(bottom: 6.0),
                child: InkWell(
                  onTap: () {
                    ref.read(languageNotifierProvider.notifier).setLanguage(lang);
                    Navigator.pop(ctx);
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.emeraldDeep.withValues(alpha: 0.08)
                          : Colors.grey.withValues(alpha: 0.04),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected
                            ? AppColors.emeraldDeep
                            : AppColors.surfaceBorder,
                        width: isSelected ? 1.5 : 1.0,
                      ),
                    ),
                    child: Row(
                      children: [
                        Text(
                          lang.flag,
                          style: const TextStyle(fontSize: 20),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                lang.displayName,
                                style: TextStyle(
                                  color: isSelected
                                      ? AppColors.emeraldDeep
                                      : AppColors.onSurfaceStrong,
                                  fontSize: 15,
                                  fontWeight: isSelected
                                      ? FontWeight.w700
                                      : FontWeight.w600,
                                ),
                              ),
                              Text(
                                lang.nativeName,
                                style: TextStyle(
                                  color: isSelected
                                      ? AppColors.emeraldDeep
                                      : AppColors.onSurfaceMuted,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (isSelected)
                          const Icon(
                            Icons.check_circle_rounded,
                            color: AppColors.emeraldDeep,
                            size: 20,
                          )
                        else
                          Icon(
                            Icons.radio_button_unchecked,
                            color: Colors.grey.shade400,
                            size: 20,
                          ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text(
                'Cancel',
                style: TextStyle(
                  color: AppColors.onSurfaceMuted,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showLogoutDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          backgroundColor: AppColors.surface,
          title: const Text(
            'Log Out',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppColors.onSurfaceStrong,
            ),
          ),
          content: const Text(
            'Are you sure you want to log out from your account?',
            style: TextStyle(
              fontSize: 14,
              color: AppColors.onSurfaceMuted,
            ),
          ),
          actionsPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text(
                'Cancel',
                style: TextStyle(
                  color: AppColors.onSurfaceMuted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(ctx);
                await ref.read(authStateNotifierProvider.notifier).logout();
                if (context.mounted) {
                  context.go(RouteNames.welcomePath);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF4D4F),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                elevation: 0,
              ),
              child: const Text(
                'Log Out',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8, top: 4),
      child: Text(
        title,
        style: const TextStyle(
          color: AppColors.onSurfaceMuted,
          fontSize: 12.5,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildSectionCard({required List<Widget> children}) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.surfaceBorder,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: children,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final homeState = ref.watch(homeStateProvider);
    final currentLanguage = ref.watch(languageProvider);
    final localized = LocalizedStrings.of(currentLanguage);
    final authState = ref.watch(authStateNotifierProvider);
    final isGuest = authState is AuthGuest;

    HomeBackgroundMode bgMode = HomeBackgroundMode.defaultMode;
    if (homeState.isRamadanMode) {
      bgMode = HomeBackgroundMode.ramadan;
    } else if (homeState.gender == Gender.female &&
        homeState.isMenstrualModeActive) {
      bgMode = HomeBackgroundMode.menstrual;
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: ModuleBackground(
        mode: bgMode,
        headerContent: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
          child: Row(
            children: [
              GestureDetector(
                onTap: () => context.pop(),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.12),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.22),
                      width: 1.2,
                    ),
                  ),
                  child: const Icon(
                    Icons.arrow_back_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              const Text(
                'Settings',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.4,
                  fontFamily: 'serif',
                ),
              ),
            ],
          ),
        ),
        bodyContent: Container(
          decoration: const BoxDecoration(
            color: Color(0xFFFBFDFB),
            borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
          ),
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 36),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Reminders & Notifications
                _buildSectionHeader('REMINDERS & NOTIFICATIONS'),
                _buildSectionCard(
                  children: [
                    SettingsCardItem(
                      icon: Icons.notifications_none_rounded,
                      iconColor: AppColors.emeraldDeep,
                      iconBgColor: const Color(0xFFE8F5E9),
                      title: 'Notification Settings',
                      subtitle: 'Configure Maghrib, dhikr, report & exact alarm alerts',
                      showDivider: true,
                      onTap: () => context.push(RouteNames.notificationSettingsPath),
                    ),
                    SettingsCardItem(
                      icon: Icons.notifications_active_outlined,
                      iconColor: AppColors.emeraldDeep,
                      iconBgColor: const Color(0xFFE8F5E9),
                      title: 'Dhikr Reminders',
                      subtitle: 'Manage daily dhikr reminder times & notifications',
                      showDivider: false,
                      onTap: () => context.push(RouteNames.zikrRemindersPath),
                    ),
                  ],
                ),

                const SizedBox(height: 22),

                // General Preferences
                _buildSectionHeader('PREFERENCES'),
                _buildSectionCard(
                  children: [
                    SettingsCardItem(
                      icon: Icons.language_rounded,
                      iconColor: AppColors.emeraldDeep,
                      iconBgColor: const Color(0xFFE8F5E9),
                      title: 'App Language',
                      subtitle: '${currentLanguage.flag} ${currentLanguage.displayName} (${currentLanguage.nativeName})',
                      showDivider: true,
                      onTap: () => _showLanguageDialog(context, ref, currentLanguage),
                    ),
                    SettingsCardItem(
                      icon: Icons.person_outline_rounded,
                      iconColor: AppColors.emeraldDeep,
                      iconBgColor: const Color(0xFFE8F5E9),
                      title: 'Account & Profile',
                      subtitle: 'Edit profile information',
                      showDivider: false,
                      onTap: () => context.push(RouteNames.editProfilePath),
                    ),
                  ],
                ),

                const SizedBox(height: 22),

                // Support & About
                _buildSectionHeader('SUPPORT & ABOUT'),
                _buildSectionCard(
                  children: [
                    SettingsCardItem(
                      icon: Icons.chat_bubble_outline_rounded,
                      iconColor: AppColors.emeraldDeep,
                      iconBgColor: const Color(0xFFE8F5E9),
                      title: 'Share a Suggestion',
                      subtitle: 'Request a feature or report a bug',
                      showDivider: true,
                      onTap: () => context.push(RouteNames.shareSuggestionPath),
                    ),
                    SettingsCardItem(
                      icon: Icons.help_outline_rounded,
                      iconColor: AppColors.emeraldDeep,
                      iconBgColor: const Color(0xFFE8F5E9),
                      title: 'Help & Support',
                      subtitle: 'FAQs, contact our team',
                      showDivider: true,
                      onTap: () => _launchUrl(context, _supportUrl),
                    ),
                    SettingsCardItem(
                      icon: Icons.shield_outlined,
                      iconColor: AppColors.emeraldDeep,
                      iconBgColor: const Color(0xFFE8F5E9),
                      title: 'Privacy & Security',
                      subtitle: 'Terms of service & privacy guidelines',
                      showDivider: true,
                      onTap: () => _launchUrl(context, _privacyUrl),
                    ),
                    SettingsCardItem(
                      icon: Icons.info_outline_rounded,
                      iconColor: AppColors.emeraldDeep,
                      iconBgColor: const Color(0xFFE8F5E9),
                      title: 'About Amaal Tracker',
                      subtitle: 'App version, credits and more',
                      showDivider: true,
                      onTap: () => _showAboutSheet(context),
                    ),
                    SettingsCardItem(
                      icon: Icons.people_outline_rounded,
                      iconColor: AppColors.emeraldDeep,
                      iconBgColor: const Color(0xFFE8F5E9),
                      title: 'Contributors',
                      subtitle: 'Meet the team behind Amaal Tracker',
                      showDivider: false,
                      onTap: () => context.push(RouteNames.contributorsPath),
                    ),
                  ],
                ),

                const SizedBox(height: 22),

                // Account Actions
                _buildSectionHeader('ACCOUNT'),
                if (isGuest)
                  Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFFBF0),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: AppColors.accentGold.withValues(alpha: 0.3),
                        width: 1,
                      ),
                    ),
                    child: SettingsCardItem(
                      icon: Icons.login_rounded,
                      iconColor: AppColors.accentGold,
                      iconBgColor: AppColors.accentGold.withValues(alpha: 0.15),
                      title: localized.guestSignInOrCreateAccount,
                      titleColor: AppColors.accentGold,
                      subtitle: localized.guestSignInSubtitle,
                      trailing: const Icon(
                        Icons.chevron_right_rounded,
                        color: AppColors.accentGold,
                        size: 20,
                      ),
                      showDivider: false,
                      onTap: () => context.push(RouteNames.loginPath),
                    ),
                  )
                else
                  Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF7F7),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: const Color(0xFFFFE3E3),
                        width: 1,
                      ),
                    ),
                    child: SettingsCardItem(
                      icon: Icons.logout_rounded,
                      iconColor: const Color(0xFFFF4D4F),
                      iconBgColor: const Color(0xFFFFECEC),
                      title: 'Log Out',
                      titleColor: const Color(0xFFFF4D4F),
                      subtitle: 'Sign out from this device',
                      trailing: const Icon(
                        Icons.chevron_right_rounded,
                        color: Color(0xFFFF4D4F),
                        size: 20,
                      ),
                      showDivider: false,
                      onTap: () => _showLogoutDialog(context, ref),
                    ),
                  ),

                const SizedBox(height: 32),

                // App Version Footer
                const Center(
                  child: Text(
                    'Amaal Tracker v1.0.0 (Build 1)\nDedicated to helping your daily spiritual journey',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.onSurfaceMuted,
                      fontSize: 12,
                      height: 1.4,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
