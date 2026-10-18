import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../app/localization/app_strings_localized.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../constants/enums/app_language.dart';
import '../utils/report_formatters.dart';

/// Row of three stat tiles: Completed, Missed, and Skipped.
///
/// Designed to be responsive, gracefully handling narrow screens and up to 1.3x text scaling
/// without text overflow or clipped numbers.
class CompletionSummaryRow extends StatelessWidget {
  final int completed;
  final int missed;
  final int skipped;

  const CompletionSummaryRow({
    super.key,
    required this.completed,
    required this.missed,
    required this.skipped,
  });

  @override
  Widget build(BuildContext context) {
    final strings = LocalizedStrings.of(AppLanguage.english);

    return Row(
      children: [
        // 1. Completed Tile
        Expanded(
          child: _StatTile(
            count: completed,
            label: strings.completed,
            icon: Icons.check_rounded,
            badgeBgColor: const Color(0xFFDCFCE7),
            iconColor: const Color(0xFF16A34A),
            tileBgColor: const Color(0xFFF0FDF4),
            borderColor: const Color(0xFFDCFCE7),
          ),
        ),

        const SizedBox(width: AppSpacing.xs + 2),

        // 2. Missed Tile
        Expanded(
          child: _StatTile(
            count: missed,
            label: strings.missed,
            icon: Icons.close_rounded,
            badgeBgColor: const Color(0xFFFEE2E2),
            iconColor: AppColors.error,
            tileBgColor: const Color(0xFFFEF2F2),
            borderColor: const Color(0xFFFEE2E2),
          ),
        ),

        const SizedBox(width: AppSpacing.xs + 2),

        // 3. Skipped Tile
        Expanded(
          child: _StatTile(
            count: skipped,
            label: strings.skipped,
            icon: Icons.remove_rounded,
            badgeBgColor: const Color(0xFFE2E8F0),
            iconColor: const Color(0xFF64748B),
            tileBgColor: const Color(0xFFF8FAFC),
            borderColor: const Color(0xFFE2E8F0),
          ),
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  final int count;
  final String label;
  final IconData icon;
  final Color badgeBgColor;
  final Color iconColor;
  final Color tileBgColor;
  final Color borderColor;

  const _StatTile({
    required this.count,
    required this.label,
    required this.icon,
    required this.badgeBgColor,
    required this.iconColor,
    required this.tileBgColor,
    required this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: '$label: $count',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
        decoration: BoxDecoration(
          color: tileBgColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: borderColor, width: 1),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Status Icon Badge
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: badgeBgColor,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Icon(
                  icon,
                  size: 14,
                  color: iconColor,
                ),
              ),
            ),

            const SizedBox(height: 6),

            // Metric Number
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                ReportFormatters.formatNumber(count),
                style: GoogleFonts.inter(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.onSurfaceStrong,
                  height: 1.1,
                ),
              ),
            ),

            const SizedBox(height: 2),

            // Status Caption
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                style: GoogleFonts.inter(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: AppColors.onSurfaceMuted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
