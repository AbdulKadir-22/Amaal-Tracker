import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../domain/enums/habit_frequency.dart';

class HabitFrequencySelector extends StatelessWidget {
  final HabitFrequency selectedFrequency;
  final ValueChanged<HabitFrequency> onFrequencyChanged;

  const HabitFrequencySelector({
    super.key,
    required this.selectedFrequency,
    required this.onFrequencyChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xs),
      decoration: BoxDecoration(
        color: AppColors.habitSegmentBg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [HabitFrequency.daily, HabitFrequency.weekly].map((
          frequency,
        ) {
          final isSelected = frequency == selectedFrequency;
          final title = switch (frequency) {
            HabitFrequency.daily => 'Daily',
            HabitFrequency.weekly => 'Weekly',
            HabitFrequency.custom => 'Custom',
          };

          return Expanded(
            child: GestureDetector(
              onTap: () => onFrequencyChanged(frequency),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.habitPrimary
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.08),
                            blurRadius: 4,
                            offset: const Offset(0, 1),
                          ),
                        ]
                      : null,
                ),
                child: Center(
                  child: Text(
                    title,
                    style: GoogleFonts.inter(
                      fontSize: 13.5,
                      fontWeight: isSelected
                          ? FontWeight.w600
                          : FontWeight.w500,
                      color: isSelected
                          ? Colors.white
                          : AppColors.habitSegmentInactiveText,
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
