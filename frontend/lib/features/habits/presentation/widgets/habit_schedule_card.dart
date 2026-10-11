import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/utils/date_time_formatter.dart';
import '../../domain/entities/habit_entity.dart';
import '../../domain/enums/habit_frequency.dart';

class HabitScheduleCard extends StatelessWidget {
  final HabitEntity habit;

  const HabitScheduleCard({super.key, required this.habit});

  @override
  Widget build(BuildContext context) {
    final freqText = switch (habit.frequency) {
      HabitFrequency.daily => 'Daily',
      HabitFrequency.weekly => 'Weekly',
      HabitFrequency.custom => 'Custom',
    };

    final preferredTimeText = habit.preferredTime != null
        ? DateTimeFormatter.time(habit.preferredTime!)
        : 'Not set';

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
          // Header Row
          Row(
            children: const [
              Icon(
                Icons.calendar_today_rounded,
                size: 18,
                color: AppColors.habitPrimary,
              ),
              SizedBox(width: 6),
              Text(
                'Schedule',
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.onSurface,
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.md),

          // Two side-by-side columns: Frequency and Preferred Time
          Row(
            children: [
              // Frequency Column
              Expanded(
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: AppColors.habitBannerIconBg,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.repeat_rounded,
                        color: AppColors.habitPrimary,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm + 2),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Frequency',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: AppColors.onSurfaceMuted,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          freqText,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Preferred Time Column
              Expanded(
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF6FF), // Soft blue tint
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.access_time_rounded,
                        color: Color(0xFF2563EB),
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm + 2),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Preferred Time',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: AppColors.onSurfaceMuted,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          preferredTimeText,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
