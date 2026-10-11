import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';

class HabitHistorySummaryRow extends StatelessWidget {
  final int completed;
  final int missed;
  final int skipped;
  final int completionPercent;

  const HabitHistorySummaryRow({
    super.key,
    required this.completed,
    required this.missed,
    required this.skipped,
    required this.completionPercent,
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
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Monthly Summary',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.onSurface,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              // 1. Completed
              Expanded(
                child: _SummaryStatCol(
                  icon: Icons.check_circle_rounded,
                  iconColor: AppColors.habitPrimary,
                  value: '$completed',
                  label: 'Completed',
                ),
              ),
              _buildDivider(),

              // 2. Missed
              Expanded(
                child: _SummaryStatCol(
                  icon: Icons.cancel_rounded,
                  iconColor: AppColors.error,
                  value: '$missed',
                  label: 'Missed',
                ),
              ),
              _buildDivider(),

              // 3. Skipped
              Expanded(
                child: _SummaryStatCol(
                  icon: Icons.remove_circle_rounded,
                  iconColor: const Color(0xFF6B7280),
                  value: '$skipped',
                  label: 'Skipped',
                ),
              ),
              _buildDivider(),

              // 4. Completion Rate
              Expanded(
                child: _SummaryStatCol(
                  icon: Icons.pie_chart_rounded,
                  iconColor: AppColors.habitPrimary,
                  value: '$completionPercent%',
                  label: 'Completion',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return Container(height: 32, width: 1, color: AppColors.surfaceBorder);
  }
}

class _SummaryStatCol extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;

  const _SummaryStatCol({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, size: 18, color: iconColor),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: AppColors.onSurface,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w500,
            color: AppColors.onSurfaceMuted,
          ),
        ),
      ],
    );
  }
}
