import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../constants/app/app_strings.dart';
import '../../domain/models/streak_stats.dart';
import 'habit_stat_tile.dart';

class HabitStatTileRow extends StatelessWidget {
  final StreakStats stats;

  const HabitStatTileRow({super.key, required this.stats});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Longest Streak Tile
        Expanded(
          child: HabitStatTile(
            icon: Icons.emoji_events_rounded,
            iconColor: const Color(0xFFD97706),
            iconBgColor: const Color(0xFFFEF3C7),
            value: '${stats.longestStreak}',
            label: AppStrings.habitLongestStreak,
          ),
        ),

        const SizedBox(width: AppSpacing.sm),

        // Total Days Tile
        Expanded(
          child: HabitStatTile(
            icon: Icons.calendar_today_rounded,
            iconColor: AppColors.habitPrimary,
            iconBgColor: AppColors.habitBannerIconBg,
            value: '${stats.totalDaysCompleted}',
            label: AppStrings.habitTotalDays,
          ),
        ),

        const SizedBox(width: AppSpacing.sm),

        // Completion Rate Tile
        Expanded(
          child: HabitStatTile(
            icon: Icons.pie_chart_rounded,
            iconColor: const Color(0xFF2563EB),
            iconBgColor: const Color(0xFFDBEAFE),
            value: '${stats.completionRate}%',
            label: AppStrings.habitCompletionRate,
          ),
        ),
      ],
    );
  }
}
