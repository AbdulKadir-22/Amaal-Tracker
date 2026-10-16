import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../../app/localization/app_strings_localized.dart';
import '../../../../../app/theme/app_colors.dart';
import '../../../../../app/theme/app_spacing.dart';
import '../../../../../constants/enums/app_language.dart';
import '../../../domain/models/ibadah_progress.dart';
import '../../providers/report_detail_provider.dart';
import '../../utils/report_detail_formatters.dart';
import '../../utils/report_formatters.dart';

/// Single activity history row for a specific day in the Report Detail screen.
class ReportDetailHistoryItem extends StatelessWidget {
  final IbadahDailyPoint point;
  final IbadahUnit unit;
  final DateTime today;

  const ReportDetailHistoryItem({
    super.key,
    required this.point,
    required this.unit,
    required this.today,
  });

  @override
  Widget build(BuildContext context) {
    final strings = LocalizedStrings.of(AppLanguage.english);

    final dateLabel = ReportDetailFormatters.formatHistoryDate(
      point.date,
      today,
      strings,
    );
    final unitStr = ReportDetailFormatters.formatUnit(unit, strings);
    final hasTarget = point.target > 0;
    final isDone = hasTarget && point.completed >= point.target;
    final ratio = hasTarget
        ? (point.completed / point.target).clamp(0.0, 1.0)
        : (point.completed > 0 ? 1.0 : 0.0);

    return Semantics(
      label: '$dateLabel: ${point.completed} of ${point.target} $unitStr',
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm + 2,
        ),
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: AppColors.surfaceBorder.withValues(alpha: 0.7),
            width: 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Row: Date & Status Badge
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  dateLabel,
                  style: GoogleFonts.inter(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.onSurfaceStrong,
                  ),
                ),
                _buildStatusBadge(isDone, hasTarget, strings),
              ],
            ),
            const SizedBox(height: 6),

            // Middle Row: Progress Bar
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: SizedBox(
                height: 6,
                child: LinearProgressIndicator(
                  value: ratio,
                  backgroundColor: AppColors.progressTrack,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    isDone ? AppColors.success : AppColors.primaryLight,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),

            // Bottom Row: Completed / Target + Unit
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  hasTarget
                      ? '${ReportFormatters.formatNumber(point.completed)} / ${ReportFormatters.formatNumber(point.target)} $unitStr'
                      : '${ReportFormatters.formatNumber(point.completed)} $unitStr',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppColors.onSurfaceMuted,
                  ),
                ),
                if (hasTarget)
                  Text(
                    ReportFormatters.formatPercent(point.percent),
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isDone ? AppColors.success : AppColors.primaryLight,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge(
    bool isDone,
    bool hasTarget,
    LocalizedStrings strings,
  ) {
    if (isDone) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: AppColors.successBg,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.check_circle_rounded,
              size: 13,
              color: AppColors.success,
            ),
            const SizedBox(width: 4),
            Text(
              strings.completed,
              style: GoogleFonts.inter(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppColors.success,
              ),
            ),
          ],
        ),
      );
    }

    if (point.completed > 0) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: AppColors.habitBannerIconBg,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          'Active',
          style: GoogleFonts.inter(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: AppColors.primaryLight,
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        strings.missed,
        style: GoogleFonts.inter(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: AppColors.onSurfaceMuted,
        ),
      ),
    );
  }
}
