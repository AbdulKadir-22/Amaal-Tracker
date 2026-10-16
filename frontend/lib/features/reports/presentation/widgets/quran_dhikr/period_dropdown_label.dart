import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../../app/theme/app_colors.dart';

/// Trailing sub-period dropdown selector for Quran and Dhikr progress cards.
///
/// Displays the active period label with a subtle chevron, opening a styled
/// popup menu with available options on tap.
class PeriodDropdownLabel<T> extends StatelessWidget {
  final T selectedValue;
  final List<T> items;
  final String Function(T) labelBuilder;
  final ValueChanged<T> onSelected;

  const PeriodDropdownLabel({
    super.key,
    required this.selectedValue,
    required this.items,
    required this.labelBuilder,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final currentLabel = labelBuilder(selectedValue);

    return PopupMenuButton<T>(
      initialValue: selectedValue,
      onSelected: onSelected,
      elevation: 6,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: AppColors.surfaceBorder.withValues(alpha: 0.8),
          width: 1,
        ),
      ),
      color: AppColors.surface,
      itemBuilder: (context) {
        return items.map((item) {
          final isSelected = item == selectedValue;
          return PopupMenuItem<T>(
            value: item,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  labelBuilder(item),
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected
                        ? AppColors.primaryDark
                        : AppColors.onSurfaceStrong,
                  ),
                ),
                if (isSelected)
                  const Icon(
                    Icons.check_rounded,
                    size: 16,
                    color: AppColors.primaryDark,
                  ),
              ],
            ),
          );
        }).toList();
      },
      child: Semantics(
        button: true,
        label: 'Selected period: $currentLabel. Tap to change',
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                currentLabel,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryDark,
                ),
              ),
              const SizedBox(width: 3),
              const Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 16,
                color: AppColors.primaryDark,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
