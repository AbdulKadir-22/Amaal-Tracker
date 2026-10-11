import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../constants/app/app_strings.dart';

class HabitStreakHero extends StatelessWidget {
  final int currentStreak;

  const HabitStreakHero({super.key, required this.currentStreak});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Flame illustration composition
        Container(
          width: 88,
          height: 88,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const RadialGradient(
              colors: [Color(0xFFFFEDD5), Color(0xFFFED7AA)],
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFF97316).withValues(alpha: 0.25),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: const Center(
            child: Icon(
              Icons.local_fire_department_rounded,
              size: 54,
              color: Color(0xFFEA580C),
            ),
          ),
        ),

        const SizedBox(height: AppSpacing.sm),

        // Big Days text
        Text(
          '$currentStreak Days',
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
            color: AppColors.onSurface,
          ),
        ),

        const SizedBox(height: 2),

        // Current Streak label
        const Text(
          AppStrings.habitCurrentStreak,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w500,
            color: AppColors.onSurfaceMuted,
          ),
        ),
      ],
    );
  }
}
