import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../../app/theme/app_colors.dart';
import '../../../../../app/theme/app_spacing.dart';
import '../../../domain/models/recent_reading_day.dart';

/// Single day chip in the Recent Reading strip.
///
/// Visual rules:
/// - Goal met or pages > 0: Soft green container with dark green text.
/// - Past day with 0 pages: Soft red container with muted red text.
/// - Today (not yet read) & Future days: Neutral muted container (never red).
class RecentReadingDayChip extends StatelessWidget {
  final RecentReadingDay day;

  const RecentReadingDayChip({
    super.key,
    required this.day,
  });

  @override
  Widget build(BuildContext context) {
    final (bgColor, textColor, borderColor) = _getColors();
    final weekdayLabel = _formatWeekday(day.date.weekday);

    return Semantics(
      label: '$weekdayLabel: ${day.pages} pages read${day.goalMet ? ', goal completed' : ''}',
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xs + 2,
          vertical: AppSpacing.xs + 4,
        ),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: borderColor,
            width: day.isToday ? 1.5 : 1.0,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              weekdayLabel,
              style: GoogleFonts.inter(
                fontSize: 11,
                fontWeight: day.isToday ? FontWeight.w700 : FontWeight.w600,
                color: textColor,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              '${day.pages} pgs',
              style: GoogleFonts.inter(
                fontSize: 10,
                fontWeight: FontWeight.w500,
                color: textColor.withValues(alpha: 0.9),
              ),
            ),
          ],
        ),
      ),
    );
  }

  (Color bg, Color text, Color border) _getColors() {
    // 1. Pages read > 0 or goal met: soft green
    if (day.pages > 0 || day.goalMet) {
      return (
        AppColors.successBg,
        AppColors.emeraldDeep,
        AppColors.emeraldDeep.withValues(alpha: 0.2),
      );
    }

    // 2. Today not yet read or future day: neutral muted (NEVER red)
    if (day.isToday || day.isFuture) {
      return (
        const Color(0xFFF5F7F5),
        AppColors.textSecondary,
        day.isToday
            ? AppColors.emeraldDeep.withValues(alpha: 0.4)
            : AppColors.surfaceBorder.withValues(alpha: 0.6),
      );
    }

    // 3. Past day with 0 pages: soft red
    return (
      AppColors.errorBg,
      AppColors.error,
      AppColors.error.withValues(alpha: 0.2),
    );
  }

  static String _formatWeekday(int weekday) {
    switch (weekday) {
      case DateTime.monday:
        return 'Mon';
      case DateTime.tuesday:
        return 'Tue';
      case DateTime.wednesday:
        return 'Wed';
      case DateTime.thursday:
        return 'Thu';
      case DateTime.friday:
        return 'Fri';
      case DateTime.saturday:
        return 'Sat';
      case DateTime.sunday:
        return 'Sun';
      default:
        return '';
    }
  }
}
