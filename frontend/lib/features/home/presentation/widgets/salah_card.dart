import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';

/// A single salah card showing icon, name, time, and completion status.
class SalahCard extends StatelessWidget {
  final String name;
  final String time;
  final IconData icon;
  final bool isCompleted;

  const SalahCard({
    super.key,
    required this.name,
    required this.time,
    required this.icon,
    required this.isCompleted,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // TODO: Phase 3 navigation — navigate to salah detail
      },
      child: Container(
        width: 68,
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
        decoration: BoxDecoration(
          color: isCompleted
              ? AppColors.primaryLight.withValues(alpha: 0.15)
              : Colors.white.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isCompleted
                ? AppColors.primaryLight.withValues(alpha: 0.3)
                : Colors.white.withValues(alpha: 0.1),
            width: 1,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Time-of-day icon
            Icon(
              icon,
              color: isCompleted
                  ? AppColors.accentGold
                  : AppColors.textMuted,
              size: 22,
            ),
            const SizedBox(height: 6),

            // Salah name
            Text(
              name,
              style: TextStyle(
                color: isCompleted
                    ? AppColors.textPrimary
                    : AppColors.textMuted,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 2),

            // Time
            Text(
              time,
              style: TextStyle(
                color: isCompleted
                    ? AppColors.textSecondary.withValues(alpha: 0.8)
                    : AppColors.textMuted.withValues(alpha: 0.6),
                fontSize: 9.5,
                fontWeight: FontWeight.w400,
              ),
            ),
            const SizedBox(height: 8),

            // Status indicator
            _StatusCircle(isCompleted: isCompleted),
          ],
        ),
      ),
    );
  }
}

/// Completion indicator — filled green check or dashed empty circle.
class _StatusCircle extends StatelessWidget {
  final bool isCompleted;
  const _StatusCircle({required this.isCompleted});

  @override
  Widget build(BuildContext context) {
    if (isCompleted) {
      return Container(
        width: 22,
        height: 22,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: Color(0xFF2E7D32),
        ),
        child: const Icon(
          Icons.check_rounded,
          color: Colors.white,
          size: 14,
        ),
      );
    }

    // Dashed empty circle
    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: AppColors.textMuted.withValues(alpha: 0.4),
          width: 1.5,
        ),
      ),
    );
  }
}
