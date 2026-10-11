import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../constants/app/app_strings.dart';
import '../../domain/models/habit_heatmap_level.dart';
import 'habit_streak_heatmap.dart';
import 'habit_streak_heatmap_legend.dart';
import 'habit_streak_month_selector.dart';

class HabitStreakCalendarSection extends StatelessWidget {
  final DateTime selectedMonth;
  final Map<DateTime, HabitHeatmapLevel> heatmapData;
  final ValueChanged<DateTime> onMonthSelected;

  const HabitStreakCalendarSection({
    super.key,
    required this.selectedMonth,
    required this.heatmapData,
    required this.onMonthSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: RamadanColors.border, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with section title + Month Selector pill
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                AppStrings.habitStreakCalendar,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.onSurface,
                ),
              ),
              HabitStreakMonthSelector(
                selectedMonth: selectedMonth,
                onMonthSelected: onMonthSelected,
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.md),

          // Heatmap grid
          Center(
            child: HabitStreakHeatmap(
              selectedMonth: selectedMonth,
              heatmapData: heatmapData,
            ),
          ),

          const SizedBox(height: AppSpacing.md),

          // Legend row
          const HabitStreakHeatmapLegend(),
        ],
      ),
    );
  }
}
