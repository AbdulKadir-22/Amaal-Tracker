import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/di/providers.dart';
import '../../../../app/localization/app_strings_localized.dart';
import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../constants/assets/icon_assets.dart';
import '../../../../constants/enums/app_language.dart';
import '../../../auth/presentation/providers/auth_state_provider.dart';
import '../../../settings/presentation/providers/profile_state_provider.dart';
import '../providers/home_state_provider.dart';

/// Drawer sidebar for the Home screen.
/// Includes Language Selection, Settings, and Debug controls (Ramadan Mode & Gender).
class HomeSidebar extends ConsumerWidget {
  const HomeSidebar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(homeStateProvider);
    final notifier = ref.read(homeStateProvider.notifier);
    final currentLanguage = ref.watch(languageProvider);
    final languageNotifier = ref.read(languageNotifierProvider.notifier);
    final localized = LocalizedStrings.of(currentLanguage);
    final authState = ref.watch(authStateNotifierProvider);
    final profileState = ref.watch(profileStateNotifierProvider);

    final isGuest = authState is AuthGuest;
    String displayName = '';
    String displayEmail = '';

    if (profileState is ProfileLoaded && profileState.profile.name.isNotEmpty) {
      displayName = profileState.profile.name;
      displayEmail = profileState.profile.email;
    } else if (authState is AuthAuthenticated) {
      displayName = authState.user.name;
      displayEmail = authState.user.email;
    } else if (authState is AuthGuest) {
      displayName = authState.name;
      displayEmail = localized.guestNoEmail;
    }

    return Drawer(
      backgroundColor: AppColors.primaryDark,
      child: SafeArea(
        child: Column(
          children: [
            // ── App branding header ──
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 20.0,
                vertical: 24.0,
              ),
              child: Row(
                children: [
                  Image.asset(
                    IconAssets.appIconForeground,
                    width: 44,
                    height: 44,
                    errorBuilder: (context, error, stackTrace) => const Icon(
                      Icons.mosque_rounded,
                      color: AppColors.accentGold,
                      size: 44,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Text(
                        'Amaal',
                        style: TextStyle(
                          fontFamily: 'PlayfairDisplay',
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                          height: 1.0,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'TRACKER',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: AppColors.accentGold,
                          letterSpacing: 6.0,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            Divider(color: Colors.white.withValues(alpha: 0.08), height: 1),

            // ── User / Guest Info Card ──
            if (displayName.isNotEmpty) ...[
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isGuest
                          ? AppColors.accentGold.withValues(alpha: 0.3)
                          : Colors.white.withValues(alpha: 0.1),
                    ),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 16,
                        backgroundColor: isGuest
                            ? AppColors.accentGold.withValues(alpha: 0.2)
                            : AppColors.primaryMedium,
                        child: Icon(
                          isGuest
                              ? Icons.person_outline_rounded
                              : Icons.person_rounded,
                          size: 18,
                          color: isGuest ? AppColors.accentGold : Colors.white,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              displayName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              isGuest ? localized.guestModeBadge : displayEmail,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],

            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    const SizedBox(height: 8),

                    // ── Habits ──
                    ListTile(
                      leading: const Icon(
                        Icons.checklist_rounded,
                        color: AppColors.textSecondary,
                        size: 22,
                      ),
                      title: const Text(
                        'Habits',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      onTap: () {
                        Navigator.of(context).pop(); // close drawer
                        context.push(RouteNames.habitDashboardPath);
                      },
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                      ),
                    ),

                    // ── Habit Streak & Insights ──
                    ListTile(
                      leading: const Icon(
                        Icons.local_fire_department_rounded,
                        color: AppColors.textSecondary,
                        size: 22,
                      ),
                      title: const Text(
                        'Streak & Insights',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      onTap: () {
                        Navigator.of(context).pop(); // close drawer
                        context.push(RouteNames.habitStreakInsightsPath);
                      },
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                      ),
                    ),

                    // ── Reports ──
                    ListTile(
                      leading: const Icon(
                        Icons.insert_chart_outlined_rounded,
                        color: AppColors.textSecondary,
                        size: 22,
                      ),
                      title: const Text(
                        'Reports',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      onTap: () {
                        Navigator.of(context).pop(); // close drawer
                        context.push(RouteNames.reportsPath);
                      },
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                      ),
                    ),

                    // ── Share a Suggestion ──
                    ListTile(
                      leading: const Icon(
                        Icons.chat_bubble_outline_rounded,
                        color: AppColors.textSecondary,
                        size: 22,
                      ),
                      title: const Text(
                        'Share a Suggestion',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      onTap: () {
                        Navigator.of(context).pop(); // close drawer
                        context.push(RouteNames.shareSuggestionPath);
                      },
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                      ),
                    ),

                    // ── Settings ──
                    ListTile(
                      leading: const Icon(
                        Icons.settings_rounded,
                        color: AppColors.textSecondary,
                        size: 22,
                      ),
                      title: const Text(
                        'Settings',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      onTap: () {
                        Navigator.of(context).pop(); // close drawer
                        context.push(RouteNames.settingsPath);
                      },
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                      ),
                    ),

                    const SizedBox(height: 12),

                    // ── Language Selection ──
                    Divider(
                      color: Colors.white.withValues(alpha: 0.12),
                      height: 1,
                    ),
                    const SizedBox(height: 12),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20.0),
                      child: Row(
                        children: const [
                          Icon(
                            Icons.language_rounded,
                            color: AppColors.accentGold,
                            size: 16,
                          ),
                          SizedBox(width: 6),
                          Text(
                            'LANGUAGE / اللغة',
                            style: TextStyle(
                              color: AppColors.accentGold,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Language Grid / Options
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Column(
                        children: AppLanguage.values.map((lang) {
                          final isSelected = currentLanguage == lang;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 6.0),
                            child: InkWell(
                              onTap: () {
                                languageNotifier.setLanguage(lang);
                              },
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppColors.primaryLight.withValues(
                                          alpha: 0.25,
                                        )
                                      : Colors.white.withValues(alpha: 0.04),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: isSelected
                                        ? AppColors.accentGold
                                        : Colors.white.withValues(alpha: 0.08),
                                    width: isSelected ? 1.5 : 1.0,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Text(
                                      lang.flag,
                                      style: const TextStyle(fontSize: 18),
                                    ),
                                    const SizedBox(width: 10),
                                    Text(
                                      lang.nativeName,
                                      style: TextStyle(
                                        color: isSelected
                                            ? AppColors.accentGold
                                            : AppColors.textPrimary,
                                        fontSize: 14,
                                        fontWeight: isSelected
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                      ),
                                    ),
                                    const Spacer(),
                                    if (isSelected)
                                      const Icon(
                                        Icons.check_circle_rounded,
                                        color: AppColors.accentGold,
                                        size: 18,
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // ── Debug Section ──
                    Divider(
                      color: Colors.white.withValues(alpha: 0.12),
                      height: 1,
                    ),
                    const SizedBox(height: 12),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20.0),
                      child: Row(
                        children: const [
                          Icon(
                            Icons.bug_report_outlined,
                            color: AppColors.accentGold,
                            size: 16,
                          ),
                          SizedBox(width: 6),
                          Text(
                            'DEBUG / MODES',
                            style: TextStyle(
                              color: AppColors.accentGold,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 4),

                    // Ramadan Mode Switch
                    SwitchListTile(
                      value: state.isRamadanMode,
                      onChanged: (val) => notifier.toggleRamadanMode(val),
                      title: const Text(
                        'Ramadan Mode',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      activeThumbColor: AppColors.accentGold,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20.0,
                      ),
                    ),
                    const SizedBox(height: 16),

                    Divider(
                      color: Colors.white.withValues(alpha: 0.12),
                      height: 1,
                    ),
                    const SizedBox(height: 8),

                    // ── Logout or Guest Sign In ──
                    if (isGuest)
                      ListTile(
                        leading: const Icon(
                          Icons.login_rounded,
                          color: AppColors.accentGold,
                          size: 22,
                        ),
                        title: Text(
                          localized.guestSignInOrCreateAccount,
                          style: const TextStyle(
                            color: AppColors.accentGold,
                            fontSize: 14.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: Text(
                          localized.guestSignInSubtitle,
                          style: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 11,
                          ),
                        ),
                        onTap: () {
                          Navigator.of(context).pop();
                          context.push(RouteNames.loginPath);
                        },
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20,
                        ),
                      )
                    else
                      ListTile(
                        leading: const Icon(
                          Icons.logout_rounded,
                          color: Color(0xFFFF6B6B),
                          size: 22,
                        ),
                        title: const Text(
                          'Logout',
                          style: TextStyle(
                            color: Color(0xFFFF6B6B),
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        onTap: () async {
                          Navigator.of(context).pop();
                          await ref
                              .read(authStateNotifierProvider.notifier)
                              .logout();
                          if (context.mounted) {
                            context.go(RouteNames.welcomePath);
                          }
                        },
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20,
                        ),
                      ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                'v1.0.0',
                style: TextStyle(
                  color: AppColors.textMuted.withValues(alpha: 0.5),
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
