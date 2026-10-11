import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../constants/enums/gender.dart';
import '../../../../core/widgets/module_background.dart';
import '../../../home/presentation/providers/home_state_provider.dart';
import '../../../home/presentation/widgets/home_background.dart';
import '../../../home/presentation/widgets/home_sidebar.dart';
import '../providers/habit_dashboard_provider.dart';
import '../utils/habit_theme.dart';
import '../widgets/habit_dashboard_header.dart';
import '../widgets/habit_dashboard_tile.dart';
import '../widgets/habit_empty_state.dart';
import '../widgets/habit_filter_tabs.dart';
import '../widgets/habit_quote_banner.dart';
import '../widgets/today_progress_card.dart';

class HabitDashboardScreen extends ConsumerWidget {
  const HabitDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboardState = ref.watch(habitDashboardProvider);
    final notifier = ref.read(habitDashboardProvider.notifier);
    final homeState = ref.watch(homeStateProvider);

    // Mode-aware background matching App design system
    HomeBackgroundMode bgMode = HomeBackgroundMode.defaultMode;
    if (homeState.isRamadanMode) {
      bgMode = HomeBackgroundMode.ramadan;
    } else if (homeState.gender == Gender.female &&
        homeState.isMenstrualModeActive) {
      bgMode = HomeBackgroundMode.menstrual;
    }

    final habitTheme = HabitTheme(bgMode);

    // Show error toast if any
    ref.listen<HabitDashboardState>(habitDashboardProvider, (previous, next) {
      if (next.errorMessage != null &&
          next.errorMessage != previous?.errorMessage) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.errorMessage!),
            backgroundColor: AppColors.error,
          ),
        );
      }
    });

    return Scaffold(
      backgroundColor: Colors.transparent,
      drawer: const HomeSidebar(),
      body: ModuleBackground(
        mode: bgMode,
        headerContent: Padding(
          padding: const EdgeInsets.only(top: 8.0, bottom: 8.0),
          child: HabitDashboardHeader(
            onNotificationTap: () => context.push(RouteNames.notificationsPath),
          ),
        ),
        bodyContent: RefreshIndicator(
          color: habitTheme.primaryAccent,
          onRefresh: notifier.refresh,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.floatingNavBarContentPadding,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── 1. Today's Progress Card ──
                TodayProgressCard(
                  completionPercent: dashboardState.completionPercent,
                  completedCount: dashboardState.completedToday,
                  totalCount: dashboardState.totalToday,
                  streakDays: dashboardState.currentStreak,
                  onStreakTap: () {
                    context.push(RouteNames.habitStreakInsightsPath);
                  },
                ),

                const SizedBox(height: AppSpacing.md),

                // ── 2. Motivational Quote Row ──
                HabitQuoteBanner(
                  onTap: () {
                    // Static row per spec; can navigate to insights in future
                  },
                ),

                const SizedBox(height: AppSpacing.md),

                // ── 3. Filter Tabs (All | Daily | Weekly | Personal) ──
                HabitFilterTabs(
                  activeFilter: dashboardState.activeFilter,
                  onFilterChanged: notifier.setFilter,
                ),

                const SizedBox(height: AppSpacing.md),

                // ── 4. Habit List / Empty State ──
                if (dashboardState.isLoading &&
                    dashboardState.allHabits.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 40.0),
                    child: Center(
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(
                          AppColors.habitPrimary,
                        ),
                      ),
                    ),
                  )
                else if (dashboardState.filteredHabits.isEmpty)
                  HabitEmptyState(
                    onAddHabit: () async {
                      await context.push(RouteNames.addHabitPath);
                      notifier.refresh();
                    },
                  )
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    padding: EdgeInsets.zero,
                    itemCount: dashboardState.filteredHabits.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: AppSpacing.sm + 2),
                    itemBuilder: (context, index) {
                      final habit = dashboardState.filteredHabits[index];
                      final todayStatus =
                          dashboardState.todayStatusByHabitId[habit.id];

                      return HabitDashboardTile(
                        habit: habit,
                        todayStatus: todayStatus,
                        onToggle: () =>
                            notifier.toggleHabitCompletion(habit.id),
                        onTap: () {
                          // Phase 4 Details stub / route
                          context.push(
                            RouteNames.habitDetailsPath.replaceFirst(
                              ':id',
                              habit.id,
                            ),
                          );
                        },
                      );
                    },
                  ),

                const SizedBox(height: AppSpacing.lg),

                // ── 5. Add Habit Full-Width Button ──
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    key: const Key('add_habit_button'),
                    onPressed: () async {
                      await context.push(RouteNames.addHabitPath);
                      notifier.refresh();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: habitTheme.primaryAccent,
                      foregroundColor: Colors.white,
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    icon: const Icon(
                      Icons.add_circle_outline_rounded,
                      size: 20,
                    ),
                    label: const Text(
                      'Add Habit',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
