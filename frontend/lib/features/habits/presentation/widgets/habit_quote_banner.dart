import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';

class HabitQuoteBanner extends StatelessWidget {
  final VoidCallback? onTap;

  const HabitQuoteBanner({super.key, this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: 12,
        ),
        decoration: BoxDecoration(
          color: AppColors.habitBannerBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.habitBannerBorder, width: 1),
        ),
        child: Row(
          children: [
            // Sprout icon
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: AppColors.habitBannerIconBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.spa_rounded,
                color: AppColors.habitBannerIcon,
                size: 20,
              ),
            ),

            const SizedBox(width: AppSpacing.sm + 4),

            // Quote text
            const Expanded(
              child: Text(
                '"Consistency in small things leads to big changes."',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.habitPrimaryDark,
                  fontStyle: FontStyle.italic,
                  height: 1.3,
                ),
              ),
            ),

            const SizedBox(width: AppSpacing.xs),

            // Chevron arrow
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.habitBannerSubtitle,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}
