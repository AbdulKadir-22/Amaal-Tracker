import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../theme/app_colors.dart';
import '../../core/widgets/navigation/main_shell_scaffold.dart';
import '../../features/auth/presentation/screens/choose_gender_screen.dart';
import '../../features/auth/presentation/screens/email_verification_screen.dart';
import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/password_reset_success_screen.dart';
import '../../features/auth/presentation/screens/reset_password_screen.dart';
import '../../features/auth/presentation/screens/signup_screen.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/auth/presentation/screens/welcome_screen.dart';
import '../../features/home/presentation/screens/fasting_placeholder_screen.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/home/presentation/screens/menstrual_mode_screen.dart';
import '../../features/notifications/presentation/screens/notifications_screen.dart';
import '../../features/notifications/presentation/screens/notification_settings_screen.dart';
import '../../features/notifications/presentation/screens/permission_onboarding_screen.dart';
import '../../features/qibla/presentation/screens/qibla_screen.dart';
import '../../features/settings/presentation/screens/edit_profile_screen.dart';
import '../../features/settings/presentation/screens/profile_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import '../../features/settings/presentation/screens/share_suggestion_screen.dart';
import '../../features/quran/presentation/providers/surah_list_provider.dart';
import '../../features/quran/presentation/screens/bookmarks_screen.dart';
import '../../features/quran/presentation/screens/quran_home_screen.dart';
import '../../features/quran/presentation/screens/quran_reader_args.dart';
import '../../features/quran/presentation/screens/quran_reader_screen.dart';
import '../../features/quran/presentation/screens/reading_progress_screen.dart';
import '../../features/quran/presentation/screens/surah_list_screen.dart';
import '../../features/salah/presentation/screens/monthly_calendar_screen.dart';
import '../../features/salah/presentation/screens/prayer_history_screen.dart';
import '../../features/salah/presentation/screens/salah_detail_screen.dart';
import '../../features/salah/presentation/screens/nafl_prayer_details_screen.dart';
import '../../features/salah/presentation/screens/nafl_prayers_screen.dart';
import '../../features/salah/presentation/screens/salah_overview_screen.dart';
import '../../features/dua/domain/entities/category_entity.dart';
import '../../features/dua/domain/entities/custom_dua_entity.dart';
import '../../features/dua/domain/entities/dua_entity.dart';
import '../../features/dua/presentation/screens/add_custom_dua_screen.dart';
import '../../features/dua/presentation/screens/dua_categories_screen.dart';
import '../../features/dua/presentation/screens/dua_detail_screen.dart';
import '../../features/dua/presentation/screens/dua_list_screen.dart';
import '../../features/dua/presentation/screens/my_duas_screen.dart';
import '../../features/self_reflection/presentation/screens/self_reflection_placeholder_screen.dart';
import '../../features/zikr/presentation/screens/my_zikr_screen.dart';
import '../../features/zikr/presentation/screens/zikr_counter_screen.dart';
import '../../features/zikr/presentation/screens/zikr_history_screen.dart';
import '../../features/zikr/presentation/screens/zikr_overview_screen.dart';
import '../../features/zikr/presentation/screens/zikr_reminders_screen.dart';
import '../../features/journal/presentation/screens/journal_list_screen.dart';
import '../../features/journal/presentation/screens/new_journal_screen.dart';
import '../../features/journal/presentation/screens/view_journal_screen.dart';
import '../../features/journal/presentation/screens/edit_journal_screen.dart';
import '../../features/habits/presentation/screens/add_edit_habit_screen.dart';
import '../../features/habits/presentation/screens/habit_dashboard_screen.dart';
import '../../features/habits/presentation/screens/habit_details_screen.dart';
import '../../features/habits/presentation/screens/habit_history_screen.dart';
import '../../features/habits/presentation/screens/habit_streak_insights_screen.dart';
import '../../features/reports/domain/models/ibadah_progress.dart';
import '../../features/reports/presentation/screens/report_detail_screen.dart';
import '../../features/reports/presentation/screens/reports_screen.dart';
import '../../features/reports/presentation/screens/quran_dhikr_screen.dart';
import '../../features/reports/presentation/screens/achievements_screen.dart';
import '../../features/reports/presentation/screens/share_progress_screen.dart';
import '../../features/reports/presentation/screens/overview_screen.dart';
import '../../features/reports/presentation/screens/prayer_report_screen.dart';
import '../../features/contributors/data/contributors_repository.dart';
import '../../features/contributors/presentation/screens/contributors_listing_screen.dart';
import '../../features/contributors/presentation/screens/contributor_details_screen.dart';
import 'route_names.dart';

abstract class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: RouteNames.splashPath,
    routes: [
      // ── Root / Auth Routes (Full-screen, no bottom navigation bar) ──
      GoRoute(
        name: RouteNames.splash,
        path: RouteNames.splashPath,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        name: RouteNames.welcome,
        path: RouteNames.welcomePath,
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        name: RouteNames.login,
        path: RouteNames.loginPath,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        name: RouteNames.signup,
        path: RouteNames.signupPath,
        builder: (context, state) => const SignupScreen(),
      ),
      GoRoute(
        name: RouteNames.verifyEmail,
        path: RouteNames.verifyEmailPath,
        builder: (context, state) {
          String email = 'abdulkadir@example.com';
          bool isPasswordReset = false;

          if (state.extra is Map<String, dynamic>) {
            final map = state.extra as Map<String, dynamic>;
            email = map['email'] as String? ?? email;
            isPasswordReset = map['isPasswordReset'] as bool? ?? false;
          } else if (state.extra is String) {
            email = state.extra as String;
          }

          return EmailVerificationScreen(
            email: email,
            isPasswordReset: isPasswordReset,
          );
        },
      ),
      GoRoute(
        name: RouteNames.forgotPassword,
        path: RouteNames.forgotPasswordPath,
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        name: RouteNames.resetPassword,
        path: RouteNames.resetPasswordPath,
        builder: (context, state) {
          final email = state.extra as String? ?? 'abdulkadir@example.com';
          return ResetPasswordScreen(email: email);
        },
      ),
      GoRoute(
        name: RouteNames.resetPasswordSuccess,
        path: RouteNames.resetPasswordSuccessPath,
        builder: (context, state) => const PasswordResetSuccessScreen(),
      ),
      GoRoute(
        name: RouteNames.chooseGender,
        path: RouteNames.chooseGenderPath,
        builder: (context, state) {
          bool isGuest = false;
          if (state.extra is Map<String, dynamic>) {
            final map = state.extra as Map<String, dynamic>;
            isGuest = map['isGuest'] as bool? ?? false;
          } else if (state.extra is bool) {
            isGuest = state.extra as bool;
          }
          return ChooseGenderScreen(isGuest: isGuest);
        },
      ),
      GoRoute(
        name: RouteNames.qibla,
        path: RouteNames.qiblaPath,
        builder: (context, state) => const QiblaScreen(),
      ),
      GoRoute(
        name: RouteNames.permissionOnboarding,
        path: RouteNames.permissionOnboardingPath,
        builder: (context, state) => const PermissionOnboardingScreen(),
      ),
      GoRoute(
        name: RouteNames.notificationSettings,
        path: RouteNames.notificationSettingsPath,
        builder: (context, state) => const NotificationSettingsScreen(),
      ),

      // ── Main Shell Route with Stateful Tab Branches ──
      StatefulShellRoute.indexedStack(
        builder:
            (
              BuildContext context,
              GoRouterState state,
              StatefulNavigationShell navigationShell,
            ) {
              return MainShellScaffold(
                navigationShell: navigationShell,
                showBottomNav: _shouldShowBottomNav(state),
              );
            },
        branches: [
          // ── Branch 0: Home ──
          StatefulShellBranch(
            routes: [
              GoRoute(
                name: RouteNames.home,
                path: RouteNames.homePath,
                builder: (context, state) => const HomeScreen(),
              ),
              GoRoute(
                name: RouteNames.notifications,
                path: RouteNames.notificationsPath,
                builder: (context, state) => const NotificationsScreen(),
              ),
              GoRoute(
                name: RouteNames.menstrualMode,
                path: RouteNames.menstrualModePath,
                builder: (context, state) => const MenstrualModeScreen(),
              ),
            ],
          ),

          // ── Branch 1: Namaz ──
          StatefulShellBranch(
            routes: [
              GoRoute(
                name: RouteNames.namaz,
                path: RouteNames.namazPath,
                builder: (context, state) => const SalahOverviewScreen(),
              ),
              GoRoute(
                name: RouteNames.salah,
                path: RouteNames.salahPath,
                builder: (context, state) => const SalahOverviewScreen(),
              ),
              GoRoute(
                name: RouteNames.naflPrayers,
                path: RouteNames.naflPrayersPath,
                builder: (context, state) => const NaflPrayersScreen(),
              ),
              GoRoute(
                name: RouteNames.naflPrayerDetails,
                path: RouteNames.naflPrayerDetailsPath,
                builder: (context, state) {
                  final prayerId =
                      state.pathParameters['prayerId'] ?? 'tahajjud';
                  return NaflPrayerDetailsScreen(prayerId: prayerId);
                },
              ),
              GoRoute(
                name: RouteNames.salahCalendar,
                path: RouteNames.salahCalendarPath,
                builder: (context, state) => const MonthlyCalendarScreen(),
              ),
              GoRoute(
                name: RouteNames.salahHistory,
                path: RouteNames.salahHistoryPath,
                builder: (context, state) => const PrayerHistoryScreen(),
              ),
              GoRoute(
                name: RouteNames.salahDetail,
                path: RouteNames.salahDetailPath,
                builder: (context, state) {
                  final salahName = state.pathParameters['salahName'] ?? 'Fajr';
                  return SalahDetailScreen(salahName: salahName);
                },
              ),
            ],
          ),

          // ── Branch 2: Dua ──
          StatefulShellBranch(
            routes: [
              GoRoute(
                name: RouteNames.dua,
                path: RouteNames.duaPath,
                builder: (context, state) => const DuaCategoriesScreen(),
              ),
              GoRoute(
                name: RouteNames.duaList,
                path: RouteNames.duaListPath,
                builder: (context, state) {
                  CategoryEntity? category;
                  String? initialQuery;
                  if (state.extra is Map<String, dynamic>) {
                    final map = state.extra as Map<String, dynamic>;
                    category = map['category'] as CategoryEntity?;
                    initialQuery = map['initialQuery'] as String?;
                  }
                  return DuaListScreen(
                    category: category,
                    initialQuery: initialQuery,
                  );
                },
              ),
              GoRoute(
                name: RouteNames.duaDetail,
                path: RouteNames.duaDetailPath,
                builder: (context, state) {
                  String duaId = '';
                  List<DuaEntity> siblingList = const [];
                  if (state.extra is Map<String, dynamic>) {
                    final map = state.extra as Map<String, dynamic>;
                    duaId = map['duaId']?.toString() ?? '';
                    siblingList =
                        map['siblingList'] as List<DuaEntity>? ?? const [];
                  }
                  return DuaDetailScreen(
                    duaId: duaId,
                    siblingList: siblingList,
                  );
                },
              ),
              GoRoute(
                name: RouteNames.myDuas,
                path: RouteNames.myDuasPath,
                builder: (context, state) => const MyDuasScreen(),
              ),
              GoRoute(
                name: RouteNames.addCustomDua,
                path: RouteNames.addCustomDuaPath,
                builder: (context, state) {
                  final existingDua = state.extra as CustomDuaEntity?;
                  return AddCustomDuaScreen(existingDua: existingDua);
                },
              ),
              GoRoute(
                name: RouteNames.zikr,
                path: RouteNames.zikrPath,
                builder: (context, state) => const ZikrOverviewScreen(),
              ),
              GoRoute(
                name: RouteNames.myZikr,
                path: RouteNames.myZikrPath,
                builder: (context, state) {
                  int tabIndex = 0;
                  if (state.extra is Map<String, dynamic>) {
                    final map = state.extra as Map<String, dynamic>;
                    tabIndex = map['tabIndex'] as int? ?? 0;
                  } else if (state.extra is int) {
                    tabIndex = state.extra as int;
                  }
                  return MyZikrScreen(initialTabIndex: tabIndex);
                },
              ),
              GoRoute(
                name: RouteNames.zikrCounter,
                path: RouteNames.zikrCounterPath,
                builder: (context, state) {
                  String? zikrId;
                  String? title;
                  String? arabic;
                  if (state.extra is Map<String, dynamic>) {
                    final map = state.extra as Map<String, dynamic>;
                    zikrId = map['zikrId'] as String?;
                    title = map['title'] as String?;
                    arabic = map['arabic'] as String?;
                  } else if (state.extra is String) {
                    zikrId = state.extra as String;
                  }
                  return ZikrCounterScreen(
                    zikrId: zikrId,
                    zikrTitle: title,
                    zikrArabic: arabic,
                  );
                },
              ),
              GoRoute(
                name: RouteNames.zikrHistory,
                path: RouteNames.zikrHistoryPath,
                builder: (context, state) => const ZikrHistoryScreen(),
              ),
              GoRoute(
                name: RouteNames.zikrReminders,
                path: RouteNames.zikrRemindersPath,
                builder: (context, state) => const ZikrRemindersScreen(),
              ),

              // ── Quran Module Routes ──
              GoRoute(
                name: RouteNames.quranHome,
                path: RouteNames.quranHomePath,
                builder: (context, state) => const QuranHomeScreen(),
              ),
              GoRoute(
                name: RouteNames.quranSurahList,
                path: RouteNames.quranSurahListPath,
                builder: (context, state) {
                  int? initialAyah;
                  SurahListViewMode? initialViewMode;
                  if (state.extra is QuranReaderArgs) {
                    final args = state.extra as QuranReaderArgs;
                    initialAyah = args.ayahNumber;
                    if (args.juz != null) {
                      initialViewMode = SurahListViewMode.juz;
                    }
                  } else if (state.extra is SurahListViewMode) {
                    initialViewMode = state.extra as SurahListViewMode;
                  }
                  return SurahListScreen(
                    initialAyah: initialAyah,
                    initialViewMode: initialViewMode,
                  );
                },
              ),
              // Argument contract for [quranReader]:
              // QuranReaderArgs { int? surahId, int? ayahNumber, int? page, int? juz }
              // Passed via `state.extra as QuranReaderArgs?`.
              GoRoute(
                name: RouteNames.quranReader,
                path: RouteNames.quranReaderPath,
                builder: (context, state) {
                  final args = state.extra as QuranReaderArgs?;
                  return QuranReaderScreen(args: args);
                },
              ),
              GoRoute(
                name: RouteNames.quranBookmarks,
                path: RouteNames.quranBookmarksPath,
                builder: (context, state) => const BookmarksScreen(),
              ),
              GoRoute(
                name: RouteNames.quranProgress,
                path: RouteNames.quranProgressPath,
                builder: (context, state) => const ReadingProgressScreen(),
              ),
              GoRoute(
                name: RouteNames.quranGoals,
                path: RouteNames.quranGoalsPath,
                builder: (context, state) =>
                    const _QuranComingSoon(title: 'Reading Goals'),
              ),
              GoRoute(
                name: RouteNames.quranCreateGoal,
                path: RouteNames.quranCreateGoalPath,
                builder: (context, state) =>
                    const _QuranComingSoon(title: 'Create Goal'),
              ),
            ],
          ),

          // ── Branch 3: Progress ──
          StatefulShellBranch(
            routes: [
              GoRoute(
                name: RouteNames.progress,
                path: RouteNames.progressPath,
                builder: (context, state) => const OverviewScreen(),
              ),
              GoRoute(
                name: RouteNames.overview,
                path: RouteNames.overviewPath,
                builder: (context, state) => const OverviewScreen(),
              ),
              GoRoute(
                name: RouteNames.reports,
                path: RouteNames.reportsPath,
                builder: (context, state) => const ReportsScreen(),
              ),
              GoRoute(
                name: RouteNames.prayer,
                path: RouteNames.prayerPath,
                builder: (context, state) => const PrayerReportScreen(),
              ),
              GoRoute(
                name: RouteNames.quranDhikr,
                path: RouteNames.quranDhikrPath,
                builder: (context, state) => const QuranDhikrScreen(),
              ),
              GoRoute(
                name: RouteNames.achievements,
                path: RouteNames.achievementsPath,
                builder: (context, state) => const AchievementsScreen(),
              ),
              GoRoute(
                name: RouteNames.shareProgress,
                path: RouteNames.shareProgressPath,
                builder: (context, state) => const ShareProgressScreen(),
              ),
              GoRoute(
                name: RouteNames.reportDetail,
                path: RouteNames.reportDetailPath,
                builder: (context, state) {
                  final typeKey = state.pathParameters['type'] ?? 'salah';
                  final type =
                      IbadahType.tryFromKey(typeKey) ?? IbadahType.salah;
                  return ReportDetailScreen(type: type);
                },
              ),
              GoRoute(
                name: RouteNames.dailyHabits,
                path: RouteNames.dailyHabitsPath,
                builder: (context, state) => const HabitDashboardScreen(),
              ),
              GoRoute(
                name: RouteNames.habitDashboard,
                path: RouteNames.habitDashboardPath,
                builder: (context, state) => const HabitDashboardScreen(),
              ),
              GoRoute(
                name: RouteNames.habitDetails,
                path: RouteNames.habitDetailsPath,
                builder: (context, state) {
                  final id = state.pathParameters['id'] ?? '';
                  return HabitDetailsScreen(habitId: id);
                },
              ),
              GoRoute(
                name: RouteNames.habitHistory,
                path: RouteNames.habitHistoryPath,
                builder: (context, state) {
                  final id = state.pathParameters['id'] ?? '';
                  return HabitHistoryScreen(habitId: id);
                },
              ),
              GoRoute(
                name: RouteNames.habitStreakInsights,
                path: RouteNames.habitStreakInsightsPath,
                builder: (context, state) => const HabitStreakInsightsScreen(),
              ),
              GoRoute(
                path: RouteNames.habitStreakInsightsDetailPath,
                builder: (context, state) {
                  final id = state.pathParameters['id'];
                  return HabitStreakInsightsScreen(habitId: id);
                },
              ),
              GoRoute(
                name: RouteNames.addHabit,
                path: RouteNames.addHabitPath,
                builder: (context, state) => const AddEditHabitScreen(),
              ),
              GoRoute(
                name: RouteNames.editHabit,
                path: RouteNames.editHabitPath,
                builder: (context, state) {
                  final id = state.pathParameters['id'];
                  return AddEditHabitScreen(habitId: id);
                },
              ),
              GoRoute(
                name: RouteNames.selfReflection,
                path: RouteNames.selfReflectionPath,
                builder: (context, state) =>
                    const SelfReflectionPlaceholderScreen(),
              ),
              GoRoute(
                name: RouteNames.journalList,
                path: RouteNames.journalListPath,
                builder: (context, state) => const JournalListScreen(),
              ),
              GoRoute(
                name: RouteNames.journalNew,
                path: RouteNames.journalNewPath,
                builder: (context, state) => const NewJournalScreen(),
              ),
              GoRoute(
                name: RouteNames.journalView,
                path: RouteNames.journalViewPath,
                builder: (context, state) {
                  final id = state.pathParameters['id']!;
                  return ViewJournalScreen(journalId: id);
                },
              ),
              GoRoute(
                name: RouteNames.journalEdit,
                path: RouteNames.journalEditPath,
                builder: (context, state) {
                  final id = state.pathParameters['id']!;
                  return EditJournalScreen(journalId: id);
                },
              ),
              GoRoute(
                name: RouteNames.nawafil,
                path: RouteNames.nawafilPath,
                builder: (context, state) => const NaflPrayersScreen(),
              ),
              GoRoute(
                name: RouteNames.fasting,
                path: RouteNames.fastingPath,
                builder: (context, state) => const FastingPlaceholderScreen(),
              ),
            ],
          ),

          // ── Branch 4: Profile ──
          StatefulShellBranch(
            routes: [
              GoRoute(
                name: RouteNames.profile,
                path: RouteNames.profilePath,
                builder: (context, state) => const ProfileScreen(),
                routes: [
                  GoRoute(
                    name: RouteNames.editProfile,
                    path: 'edit',
                    builder: (context, state) => const EditProfileScreen(),
                  ),
                ],
              ),
              GoRoute(
                name: RouteNames.settings,
                path: RouteNames.settingsPath,
                builder: (context, state) => const SettingsScreen(),
              ),
              GoRoute(
                name: RouteNames.shareSuggestion,
                path: RouteNames.shareSuggestionPath,
                builder: (context, state) => const ShareSuggestionScreen(),
              ),
              GoRoute(
                name: RouteNames.contributors,
                path: RouteNames.contributorsPath,
                builder: (context, state) => const ContributorsListingScreen(),
              ),
              GoRoute(
                name: RouteNames.contributorDetails,
                path: RouteNames.contributorDetailsPath,
                builder: (context, state) {
                  final id = state.pathParameters['id'] ?? '';
                  final contributor = state.extra is Contributor
                      ? state.extra as Contributor
                      : null;
                  return ContributorDetailsScreen(
                    contributorId: id,
                    initialContributor: contributor,
                  );
                },
              ),
            ],
          ),
        ],
      ),
    ],
  );

  /// Helper to determine if the bottom navigation bar should be shown.
  /// Specific screens can opt out by passing `extra: {'showBottomNav': false}` in GoRouter navigation.
  static bool _shouldShowBottomNav(GoRouterState state) {
    if (state.matchedLocation == RouteNames.quranReaderPath ||
        state.matchedLocation.startsWith('${RouteNames.quranReaderPath}/')) {
      return false;
    }
    if (state.extra is Map<String, dynamic>) {
      final map = state.extra as Map<String, dynamic>;
      if (map.containsKey('showBottomNav')) {
        return map['showBottomNav'] as bool;
      }
    }
    return true;
  }
}

/// Private placeholder screen for Quran sub-features in development.
class _QuranComingSoon extends StatelessWidget {
  final String title;

  const _QuranComingSoon({required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryDark,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
          onPressed: () => context.pop(),
        ),
        title: Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.primaryMedium,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.accentGold.withValues(alpha: 0.3),
                    width: 2,
                  ),
                ),
                child: const Icon(
                  Icons.menu_book_rounded,
                  color: AppColors.accentGold,
                  size: 48,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'This section is coming soon.',
                style: TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
