import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../domain/entities/habit_entity.dart';
import '../../domain/enums/habit_frequency.dart';
import '../helpers/habit_icon_helper.dart';

class HabitDetailsHeader extends StatelessWidget {
  final HabitEntity habit;

  const HabitDetailsHeader({super.key, required this.habit});

  @override
  Widget build(BuildContext context) {
    final habitColor = Color(habit.colorValue);
    final freqText = switch (habit.frequency) {
      HabitFrequency.daily => 'Daily',
      HabitFrequency.weekly => 'Weekly',
      HabitFrequency.custom => 'Custom',
    };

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
          // Row: Icon + Name + Active/Archived Chip
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Tinted circular icon container
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: habitColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  HabitIconHelper.getIcon(habit.iconCodePoint),
                  color: habitColor,
                  size: 26,
                ),
              ),

              const SizedBox(width: AppSpacing.md),

              // Habit Name & Category Chips
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            habit.name,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: AppColors.onSurface,
                            ),
                          ),
                        ),
                        // Status badge (Active or Archived)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: habit.isArchived
                                ? AppColors.warningBg
                                : AppColors.surfaceMuted,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            habit.isArchived ? 'Archived' : 'Active',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: habit.isArchived
                                  ? AppColors.warningText
                                  : AppColors.habitPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 6),

                    // Filter / Category Chips
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        _buildChip(freqText),
                        if (habit.category.isNotEmpty)
                          _buildChip(habit.category),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),

          // Description (if present)
          if (habit.description != null &&
              habit.description!.trim().isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            const Divider(height: 1, color: AppColors.surfaceBorder),
            const SizedBox(height: AppSpacing.sm + 4),
            Text(
              habit.description!.trim(),
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.onSurfaceMuted,
                height: 1.4,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.habitSegmentBg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: AppColors.habitSegmentInactiveText,
        ),
      ),
    );
  }
}
