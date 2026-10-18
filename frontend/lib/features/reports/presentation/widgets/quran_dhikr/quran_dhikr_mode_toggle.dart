import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../../app/theme/app_colors.dart';
import '../../../../../app/theme/app_spacing.dart';
import '../../providers/quran_dhikr_provider.dart';

/// Pill segmented control toggle for switching between Quran and Dhikr dashboards.
class QuranDhikrModeToggle extends StatelessWidget {
  final QuranDhikrMode selectedMode;
  final ValueChanged<QuranDhikrMode> onModeChanged;

  const QuranDhikrModeToggle({
    super.key,
    required this.selectedMode,
    required this.onModeChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F2),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: AppColors.surfaceBorder.withValues(alpha: 0.6),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildSegment(
              context: context,
              mode: QuranDhikrMode.quran,
              label: 'Quran',
              icon: Icons.menu_book_rounded,
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: _buildSegment(
              context: context,
              mode: QuranDhikrMode.dhikr,
              label: 'Dhikr',
              icon: Icons.radio_button_checked_rounded,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSegment({
    required BuildContext context,
    required QuranDhikrMode mode,
    required String label,
    required IconData icon,
  }) {
    final isSelected = selectedMode == mode;

    return Semantics(
      button: true,
      selected: isSelected,
      label: '$label mode',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => onModeChanged(mode),
          borderRadius: BorderRadius.circular(20),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeInOut,
            decoration: BoxDecoration(
              color: isSelected ? AppColors.primaryDark : Colors.transparent,
              borderRadius: BorderRadius.circular(20),
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: AppColors.primaryDark.withValues(alpha: 0.25),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ]
                  : null,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 18,
                  color: isSelected ? Colors.white : AppColors.textSecondary,
                ),
                const SizedBox(width: AppSpacing.xs + 2),
                Text(
                  label,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                    color: isSelected ? Colors.white : AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
