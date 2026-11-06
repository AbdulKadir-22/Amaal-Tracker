import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../app/di/providers.dart';
import '../../../../app/localization/app_strings_localized.dart';
import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../constants/enums/gender.dart';
import '../../../../core/widgets/module_background.dart';
import '../../../auth/presentation/providers/auth_state_provider.dart';
import '../../../home/presentation/providers/home_state_provider.dart';
import '../../../home/presentation/widgets/home_background.dart';
import '../providers/profile_state_provider.dart';
import '../widgets/profile_avatar.dart';
import '../widgets/profile_stat_item.dart';
import '../widgets/settings_card_item.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  static const String _privacyUrl = 'https://amaal-tracker.neargrab.in/privacy';
  static const String _supportUrl = 'https://amaal-tracker.neargrab.in/support';

  String _formatDate(DateTime? date) {
    if (date == null) return 'Not set';
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final homeState = ref.watch(homeStateProvider);
    final authState = ref.watch(authStateNotifierProvider);
    final profileState = ref.watch(profileStateNotifierProvider);
    final currentLanguage = ref.watch(languageProvider);
    final localized = LocalizedStrings.of(currentLanguage);

    final isGuest = authState is AuthGuest;

    HomeBackgroundMode bgMode = HomeBackgroundMode.defaultMode;
    if (homeState.isRamadanMode) {
      bgMode = HomeBackgroundMode.ramadan;
    } else if (homeState.gender == Gender.female &&
        homeState.isMenstrualModeActive) {
      bgMode = HomeBackgroundMode.menstrual;
    }

    String name = 'User';
    String email = isGuest ? localized.guestNoEmail : 'Not set';
    Gender? userGender;
    String genderText = 'Not set';
    String dobText = 'Not set';
    String countryText = 'Not set';

    if (profileState is ProfileLoaded) {
      if (profileState.profile.name.isNotEmpty) {
        name = profileState.profile.name;
      }
      if (profileState.profile.email.isNotEmpty) {
        email = profileState.profile.email;
      } else if (isGuest) {
        email = localized.guestNoEmail;
      }
      userGender = profileState.profile.gender;
      if (userGender != null) {
        genderText = userGender.value == 'female'
            ? 'Female'
            : (userGender.value == 'male' ? 'Male' : 'Other');
      }
      dobText = _formatDate(profileState.profile.dateOfBirth);
      if (profileState.profile.country != null &&
          profileState.profile.country!.isNotEmpty) {
        countryText = profileState.profile.country!;
      }
    } else if (authState is AuthAuthenticated) {
      if (authState.user.name.isNotEmpty) {
        name = authState.user.name;
      }
      if (authState.user.email.isNotEmpty) {
        email = authState.user.email;
      }
      userGender = authState.user.gender;
      if (userGender != null) {
        genderText = userGender.value == 'female'
            ? 'Female'
            : (userGender.value == 'male' ? 'Male' : 'Other');
      }
      dobText = _formatDate(authState.user.dateOfBirth);
      if (authState.user.country != null &&
          authState.user.country!.isNotEmpty) {
        countryText = authState.user.country!;
      }
    } else if (authState is AuthGuest) {
      if (authState.name.isNotEmpty) {
        name = authState.name;
      }
      email = localized.guestNoEmail;
      userGender = authState.gender;
      if (userGender != null) {
        genderText = userGender == Gender.female ? 'Female' : 'Male';
      }
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: ModuleBackground(
        mode: bgMode,
        headerContent: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Profile',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                        fontFamily: 'serif',
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Your personal space',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.85),
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
              // Settings Gear Button
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => context.push(RouteNames.settingsPath),
                  borderRadius: BorderRadius.circular(22),
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.12),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.22),
                        width: 1.2,
                      ),
                    ),
                    child: const Icon(
                      Icons.settings_outlined,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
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
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Column(
              children: [
                // Avatar with controlled spacing
                Padding(
                  padding: const EdgeInsets.only(top: 8, bottom: 16),
                  child: Column(
                    children: [
                      ProfileAvatar(
                        radius: 52,
                        gender: userGender,
                        showEditBadge: false,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        name,
                        style: const TextStyle(
                          color: AppColors.onSurfaceStrong,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.3,
                          fontFamily: 'serif',
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        email,
                        style: const TextStyle(
                          color: AppColors.onSurfaceMuted,
                          fontSize: 13,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),

                // Stats Summary Row Card (Gender, DOB, Country)
                Container(
                  margin: const EdgeInsets.only(bottom: 20),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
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
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Expanded(
                        child: ProfileStatItem(
                          icon: userGender == Gender.female
                              ? Icons.female_rounded
                              : (userGender == Gender.male
                                  ? Icons.male_rounded
                                  : Icons.person_outline_rounded),
                          title: genderText,
                          subtitle: 'Gender',
                        ),
                      ),
                      Container(
                        height: 36,
                        width: 1,
                        color: AppColors.surfaceBorder,
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: ProfileStatItem(
                            icon: Icons.calendar_today_outlined,
                            title: dobText,
                            subtitle: 'Date of Birth',
                          ),
                        ),
                      ),
                      Container(
                        height: 36,
                        width: 1,
                        color: AppColors.surfaceBorder,
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: ProfileStatItem(
                            icon: Icons.location_on_outlined,
                            title: countryText,
                            subtitle: 'Country',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // ── Menu Action List ──
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: AppColors.surfaceBorder,
                      width: 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.02),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      SettingsCardItem(
                        icon: Icons.person_outline_rounded,
                        iconColor: AppColors.emeraldDeep,
                        iconBgColor: const Color(0xFFE8F5E9),
                        title: 'Personal Information',
                        subtitle: 'View and manage your details',
                        showDivider: true,
                        onTap: () async {
                          await context.push(RouteNames.editProfilePath);
                          ref.read(profileStateNotifierProvider.notifier).loadProfile();
                        },
                      ),
                      SettingsCardItem(
                        icon: Icons.settings_outlined,
                        iconColor: AppColors.emeraldDeep,
                        iconBgColor: const Color(0xFFE8F5E9),
                        title: 'Preferences',
                        subtitle: 'Language, Notifications',
                        showDivider: true,
                        onTap: () => context.push(RouteNames.settingsPath),
                      ),
                      SettingsCardItem(
                        icon: Icons.shield_outlined,
                        iconColor: AppColors.emeraldDeep,
                        iconBgColor: const Color(0xFFE8F5E9),
                        title: 'Privacy & Security',
                        subtitle: 'Manage your account security',
                        showDivider: true,
                        onTap: () => _launchUrl(context, _privacyUrl),
                      ),
                      SettingsCardItem(
                        icon: Icons.help_outline_rounded,
                        iconColor: AppColors.emeraldDeep,
                        iconBgColor: const Color(0xFFE8F5E9),
                        title: 'Help & Support',
                        subtitle: 'FAQs, Contact Us',
                        showDivider: true,
                        onTap: () => _launchUrl(context, _supportUrl),
                      ),
                      SettingsCardItem(
                        icon: Icons.info_outline_rounded,
                        iconColor: AppColors.emeraldDeep,
                        iconBgColor: const Color(0xFFE8F5E9),
                        title: 'About Amaal Tracker',
                        subtitle: 'App version, credits and more',
                        showDivider: false,
                        onTap: () => _showAboutSheet(context),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // ── Logout or Guest Sign In Card ──
                if (isGuest)
                  Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFFBF0),
                      borderRadius: BorderRadius.circular(20),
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
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: const Color(0xFFFFE3E3),
                        width: 1,
                      ),
                    ),
                    child: SettingsCardItem(
                      icon: Icons.logout_rounded,
                      iconColor: const Color(0xFFFF4D4F),
                      iconBgColor: const Color(0xFFFFECEC),
                      title: 'Logout',
                      titleColor: const Color(0xFFFF4D4F),
                      subtitle: 'Sign out from your account',
                      trailing: const Icon(
                        Icons.chevron_right_rounded,
                        color: Color(0xFFFF4D4F),
                        size: 20,
                      ),
                      showDivider: false,
                      onTap: () => _showLogoutDialog(context, ref),
                    ),
                  ),

                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
