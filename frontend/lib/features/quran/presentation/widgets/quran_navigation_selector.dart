import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../providers/surah_list_provider.dart';

/// Reusable segmented navigation selector for Surah and Juz views.
///
/// Styled matching the design's pill buttons with icons and dropdown indicator.
/// Designed for reuse in Phase 5 for reader jump selectors.
class QuranNavigationSelector extends StatelessWidget {
  final SurahListViewMode selectedMode;
  final ValueChanged<SurahListViewMode> onModeChanged;
  final String surahLabel;
  final String juzLabel;

  const QuranNavigationSelector({
    super.key,
    required this.selectedMode,
    required this.onModeChanged,
    this.surahLabel = 'Surah',
    this.juzLabel = 'Juz',
  });

  Widget _buildPill({
    required bool isSelected,
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 38,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? const Color(0xFFE2E8F0) : const Color(0xFFF1F5F9),
            width: 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: isSelected ? const Color(0xFF16A34A) : const Color(0xFF64748B),
            ),
            const SizedBox(width: 5),
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 12.5,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                color: isSelected ? const Color(0xFF0F172A) : const Color(0xFF64748B),
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 16,
              color: isSelected ? const Color(0xFF0F172A) : const Color(0xFF94A3B8),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildPill(
          isSelected: selectedMode == SurahListViewMode.surah,
          icon: Icons.menu_book_rounded,
          label: surahLabel,
          onTap: () => onModeChanged(SurahListViewMode.surah),
        ),
        const SizedBox(width: 8),
        _buildPill(
          isSelected: selectedMode == SurahListViewMode.juz,
          icon: Icons.bookmark_outline_rounded,
          label: juzLabel,
          onTap: () => onModeChanged(SurahListViewMode.juz),
        ),
      ],
    );
  }
}
