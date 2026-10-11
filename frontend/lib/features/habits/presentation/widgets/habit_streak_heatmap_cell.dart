import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../domain/models/habit_heatmap_level.dart';

class HabitStreakHeatmapCell extends StatelessWidget {
  final DateTime date;
  final HabitHeatmapLevel level;
  final VoidCallback? onTap;

  const HabitStreakHeatmapCell({
    super.key,
    required this.date,
    required this.level,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = switch (level) {
      HabitHeatmapLevel.completed => AppColors.habitHeatmapCompleted,
      HabitHeatmapLevel.partial => AppColors.habitHeatmapPartial,
      HabitHeatmapLevel.missed => AppColors.habitHeatmapMissed,
      HabitHeatmapLevel.none => AppColors.habitHeatmapNone,
    };

    return GestureDetector(
      onTap: onTap,
      child: Tooltip(
        message: '${date.day}/${date.month}/${date.year}: ${level.name}',
        child: Container(
          width: 18,
          height: 18,
          margin: const EdgeInsets.all(2.5),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
      ),
    );
  }
}
