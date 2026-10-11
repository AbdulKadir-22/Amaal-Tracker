import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';

class HabitHistoryLegendRow extends StatelessWidget {
  const HabitHistoryLegendRow({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildLegendDot(AppColors.habitPrimary, 'Completed'),
        const SizedBox(width: AppSpacing.md),
        _buildLegendDot(AppColors.error, 'Missed'),
        const SizedBox(width: AppSpacing.md),
        _buildLegendDot(const Color(0xFF6B7280), 'Skipped'),
      ],
    );
  }

  Widget _buildLegendDot(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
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
