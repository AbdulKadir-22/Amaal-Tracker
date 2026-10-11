import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../domain/models/habit_heatmap_level.dart';

class HabitStreakHeatmapDaySheet extends StatelessWidget {
  final DateTime date;
  final HabitHeatmapLevel level;

  const HabitStreakHeatmapDaySheet({
    super.key,
    required this.date,
    required this.level,
  });

  static const List<String> _months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  @override
  Widget build(BuildContext context) {
    final dateFormatted = '${date.day} ${_months[date.month - 1]} ${date.year}';
    final (title, desc, color) = switch (level) {
      HabitHeatmapLevel.completed => (
        'All Completed',
        'All scheduled habits were completed or skipped successfully on this day.',
        AppColors.habitHeatmapCompleted,
      ),
      HabitHeatmapLevel.partial => (
        'Partially Completed',
        'Some scheduled habits were completed or skipped.',
        const Color(0xFF16A34A),
      ),
      HabitHeatmapLevel.missed => (
        'Missed',
        'Scheduled habits were missed on this day.',
        AppColors.error,
      ),
      HabitHeatmapLevel.none => (
        'No Data',
        'No habits scheduled or tracked for this day.',
        AppColors.onSurfaceMuted,
      ),
    };

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                dateFormatted,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.onSurface,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close_rounded, size: 20),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            desc,
            style: const TextStyle(
              fontSize: 13,
              height: 1.4,
              color: AppColors.onSurfaceMuted,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
      ),
    );
  }
}
