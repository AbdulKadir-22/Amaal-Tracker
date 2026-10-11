import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../constants/app/app_strings.dart';

class HabitStreakHeatmapLegend extends StatelessWidget {
  const HabitStreakHeatmapLegend({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildLegendItem(
          color: AppColors.habitHeatmapCompleted,
          label: AppStrings.habitLegendCompleted,
        ),
        const SizedBox(width: AppSpacing.md),
        _buildLegendItem(
          color: AppColors.habitHeatmapPartial,
          label: AppStrings.habitLegendPartial,
        ),
        const SizedBox(width: AppSpacing.md),
        _buildLegendItem(
          color: AppColors.habitHeatmapMissed,
          label: AppStrings.habitLegendMissed,
        ),
      ],
    );
  }

  Widget _buildLegendItem({required Color color, required String label}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2.5),
          ),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w500,
            color: AppColors.onSurfaceMuted,
          ),
        ),
      ],
    );
  }
}
