import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';

/// A single salah card showing icon, name, time, and completion status.
/// Supports [isLocked] state for Menstrual Mode when Salah tracking is paused.
class SalahCard extends StatelessWidget {
  final String name;
  final String time;
  final IconData icon;
  final bool isCompleted;
  final bool isLocked;

  const SalahCard({
    super.key,
    required this.name,
    required this.time,
    required this.icon,
    required this.isCompleted,
    this.isLocked = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        if (isLocked) return;
        // TODO: Phase 3 navigation — navigate to salah detail
      },
      child: Container(
        width: 68,
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        decoration: BoxDecoration(
          color: isLocked
              ? Colors.white.withValues(alpha: 0.04)
              : isCompleted
                  ? AppColors.primaryLight.withValues(alpha: 0.15)
                  : Colors.white.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isLocked
                ? Colors.white.withValues(alpha: 0.06)
                : isCompleted
                    ? AppColors.primaryLight.withValues(alpha: 0.3)
                    : Colors.white.withValues(alpha: 0.1),
            width: 1,
          ),
        ),
        child: Stack(
          children: [
            if (isLocked)
              Positioned(
                right: 2,
                top: 0,
                child: Icon(
                  Icons.lock_outline_rounded,
                  color: AppColors.textMuted.withValues(alpha: 0.5),
                  size: 12,
                ),
              ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Time-of-day icon
                Icon(
                  icon,
                  color: isLocked
                      ? AppColors.textMuted.withValues(alpha: 0.4)
                      : isCompleted
                          ? AppColors.accentGold
                          : AppColors.textMuted,
                  size: 22,
                ),
                const SizedBox(height: 6),

                // Salah name
                Text(
                  name,
                  style: TextStyle(
                    color: isLocked
                        ? AppColors.textMuted.withValues(alpha: 0.5)
                        : isCompleted
                            ? AppColors.textPrimary
                            : AppColors.textMuted,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),

                // Time
                Text(
                  isLocked ? '-' : time,
                  style: TextStyle(
                    color: isLocked
                        ? AppColors.textMuted.withValues(alpha: 0.4)
                        : isCompleted
                            ? AppColors.textSecondary.withValues(alpha: 0.8)
                            : AppColors.textMuted.withValues(alpha: 0.6),
                    fontSize: 9.5,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                const SizedBox(height: 8),

                // Status indicator
                if (isLocked)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.08),
                        width: 1,
                      ),
                    ),
                    child: Text(
                      'Disabled',
                      style: TextStyle(
                        color: AppColors.textMuted.withValues(alpha: 0.5),
                        fontSize: 8.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  )
                else
                  _StatusCircle(isCompleted: isCompleted),
              ],
            ),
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
