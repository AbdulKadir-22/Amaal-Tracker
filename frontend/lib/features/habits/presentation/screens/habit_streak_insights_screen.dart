import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../constants/app/app_strings.dart';
import '../../../../constants/enums/gender.dart';
import '../../../../core/widgets/module_background.dart';
import '../../../home/presentation/providers/home_state_provider.dart';
import '../../../home/presentation/widgets/home_background.dart';
import '../providers/habit_streak_provider.dart';
import '../utils/habit_theme.dart';
import '../widgets/habit_hadith_card.dart';
import '../widgets/habit_insights_list.dart';
import '../widgets/habit_stat_tile_row.dart';
import '../widgets/habit_streak_calendar_section.dart';
import '../widgets/habit_streak_hero.dart';

class HabitStreakInsightsScreen extends ConsumerWidget {
  final String? habitId;

  const HabitStreakInsightsScreen({super.key, this.habitId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final streakState = ref.watch(habitStreakProvider(habitId));
    final notifier = ref.read(habitStreakProvider(habitId).notifier);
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

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: ModuleBackground(
        mode: bgMode,
        headerContent: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
                color: AppColors.onSurface,
                onPressed: () {
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    context.go('/habits');
                  }
                },
              ),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      AppStrings.habitStreakTitle,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: AppColors.onSurface,
                      ),
                    ),
                    SizedBox(height: 1),
                    Text(
                      AppStrings.habitStreakSubtitle,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                        color: AppColors.onSurfaceMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 48), // Balance leading back button
            ],
          ),
        ),
        bodyContent: RefreshIndicator(
          color: habitTheme.primaryAccent,
          onRefresh: () => notifier.refresh(),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: AppSpacing.sm),

                // Hero Flame & Streak Days
                HabitStreakHero(currentStreak: streakState.stats.currentStreak),

                const SizedBox(height: AppSpacing.md),

                // Motivational Hadith Card
                const HabitHadithCard(),

                const SizedBox(height: AppSpacing.md),

                // 3 Stat Tiles Row (Longest, Total Days, Completion Rate)
                HabitStatTileRow(stats: streakState.stats),

                const SizedBox(height: AppSpacing.lg),

                // Streak Calendar Heatmap Section
                HabitStreakCalendarSection(
                  selectedMonth: streakState.selectedMonth,
                  heatmapData: streakState.heatmapData,
                  onMonthSelected: (month) => notifier.selectMonth(month),
                ),

                const SizedBox(height: AppSpacing.lg),

                // Dynamic Insights List
                HabitInsightsList(insights: streakState.insights),

                // Bottom padding to clear bottom navigation bar
                const SizedBox(height: 100),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
