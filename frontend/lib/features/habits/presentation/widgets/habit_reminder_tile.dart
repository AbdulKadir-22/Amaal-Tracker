import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/utils/date_time_formatter.dart';
import '../../domain/entities/habit_entity.dart';

class HabitReminderTile extends StatelessWidget {
  final HabitEntity habit;
  final ValueChanged<bool> onToggle;
  final VoidCallback? onPickTime;

  const HabitReminderTile({
    super.key,
    required this.habit,
    required this.onToggle,
    this.onPickTime,
  });

  @override
  Widget build(BuildContext context) {
    final reminderText = habit.reminderTime != null
        ? DateTimeFormatter.time(habit.reminderTime!)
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
                Icons.notifications_active_outlined,
                size: 18,
                color: AppColors.habitPrimary,
              ),
              SizedBox(width: 6),
              Text(
                'Reminder',
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.onSurface,
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.md),

          // Main Row: Bell Icon + Texts + Switch
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: habit.reminderEnabled
                      ? AppColors.habitBannerIconBg
                      : AppColors.surfaceBorder,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.alarm_rounded,
                  color: habit.reminderEnabled
                      ? AppColors.habitPrimary
                      : AppColors.onSurfaceMuted,
                  size: 20,
                ),
              ),

              const SizedBox(width: AppSpacing.sm + 4),

              Expanded(
                child: GestureDetector(
                  onTap: habit.reminderEnabled ? onPickTime : null,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Daily Reminder',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.onSurface,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        habit.reminderEnabled ? reminderText : 'Disabled',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: habit.reminderEnabled
                              ? AppColors.habitPrimary
                              : AppColors.onSurfaceMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              Switch(
                value: habit.reminderEnabled,
                onChanged: onToggle,
                activeThumbColor: AppColors.habitPrimary,
                activeTrackColor: AppColors.habitBannerIconBg,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
