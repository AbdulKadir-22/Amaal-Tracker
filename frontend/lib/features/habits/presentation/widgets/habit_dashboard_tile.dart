import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../domain/entities/habit_entity.dart';
import '../../domain/enums/habit_frequency.dart';
import '../../domain/enums/habit_log_status.dart';
import '../helpers/habit_icon_helper.dart';

class HabitDashboardTile extends StatelessWidget {
  final HabitEntity habit;
  final HabitLogStatus? todayStatus;
  final VoidCallback onToggle;
  final VoidCallback onTap;

  const HabitDashboardTile({
    super.key,
    required this.habit,
    required this.todayStatus,
    required this.onToggle,
    required this.onTap,
  });

  String _buildSubtitle() {
    final freqText = switch (habit.frequency) {
      HabitFrequency.daily => 'Daily',
      HabitFrequency.weekly => 'Weekly',
      HabitFrequency.custom => 'Custom',
    };

    if (habit.preferredTime != null) {
      final hour = habit.preferredTime!.hour;
      final minute = habit.preferredTime!.minute.toString().padLeft(2, '0');
      final period = hour >= 12 ? 'PM' : 'AM';
      final formattedHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
      return '$freqText · $formattedHour:$minute $period';
    }

    if (habit.target > 1) {
      return '$freqText · ${habit.target} times';
    }

    if (habit.description != null && habit.description!.trim().isNotEmpty) {
      return '$freqText · ${habit.description!.trim()}';
    }

    return '$freqText · ${habit.category}';
  }

  @override
  Widget build(BuildContext context) {
    final isCompleted = todayStatus == HabitLogStatus.completed;
    final habitColor = Color(habit.colorValue);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: 12,
        ),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: RamadanColors.border, width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Left: tinted circular background with icon
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: habitColor.withValues(alpha: 0.14),
                shape: BoxShape.circle,
              ),
              child: Icon(
                HabitIconHelper.getIcon(habit.iconCodePoint),
                color: habitColor,
                size: 22,
              ),
            ),

            const SizedBox(width: AppSpacing.sm + 4),

            // Middle: Name & Subtitle
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    habit.name,
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.onSurface,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    _buildSubtitle(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppColors.onSurfaceMuted,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: AppSpacing.sm),

            // Right: completion toggle button
            GestureDetector(
              key: Key('habit_toggle_${habit.id}'),
              behavior: HitTestBehavior.opaque,
              onTap: onToggle,
              child: Padding(
                padding: const EdgeInsets.all(4.0),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isCompleted
                        ? AppColors.habitPrimary
                        : Colors.transparent,
                    border: Border.all(
                      color: isCompleted
                          ? AppColors.habitPrimary
                          : AppColors.surfaceBorder,
                      width: 2,
                    ),
                  ),
                  child: isCompleted
                      ? const Center(
                          child: Icon(
                            Icons.check_rounded,
                            size: 16,
                            color: Colors.white,
                          ),
                        )
                      : null,
                ),
              ),
            ),

            const SizedBox(width: AppSpacing.xs),

            // Subtle chevron indicator
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.onSurfaceMuted,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }
}
