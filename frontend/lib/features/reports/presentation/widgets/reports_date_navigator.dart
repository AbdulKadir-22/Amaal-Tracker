import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../app/theme/app_colors.dart';
import '../../domain/models/report_date_range.dart';
import '../utils/report_formatters.dart';

/// Date navigator bar with circular previous/next chevron buttons and a centered date label.
///
/// Disables next navigation when [canGoNext] is false to prevent viewing future dates.
class ReportsDateNavigator extends StatelessWidget {
  final ReportDateRange range;
  final bool canGoPrevious;
  final bool canGoNext;
  final bool isCurrent;
  final VoidCallback onPreviousTap;
  final VoidCallback onNextTap;
  final VoidCallback? onTodayTap;

  const ReportsDateNavigator({
    super.key,
    required this.range,
    this.canGoPrevious = true,
    required this.canGoNext,
    required this.isCurrent,
    required this.onPreviousTap,
    required this.onNextTap,
    this.onTodayTap,
  });

  @override
  Widget build(BuildContext context) {
    final dateLabel = ReportFormatters.formatDateRange(range);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // 1. Previous Period Button
          _buildChevronButton(
            icon: Icons.chevron_left_rounded,
            enabled: canGoPrevious,
            onTap: onPreviousTap,
            tooltip: 'Previous period',
          ),

          // 2. Centered Date Range + optional "Today" affordance
          Flexible(
            child: Semantics(
              header: true,
              label: 'Selected period: $dateLabel',
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: !isCurrent ? onTodayTap : null,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.calendar_today_outlined,
                        size: 17,
                        color: AppColors.onSurfaceMuted,
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          dateLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.inter(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.onSurfaceStrong,
                          ),
                        ),
                      ),
                      if (!isCurrent && onTodayTap != null) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.habitBannerIconBg,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'Today',
                            style: GoogleFonts.inter(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primaryLight,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),

          // 3. Next Period Button
          _buildChevronButton(
            icon: Icons.chevron_right_rounded,
            enabled: canGoNext,
            onTap: onNextTap,
            tooltip: 'Next period',
          ),
        ],
      ),
    );
  }

  Widget _buildChevronButton({
    required IconData icon,
    required bool enabled,
    required VoidCallback onTap,
    required String tooltip,
  }) {
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        enabled: enabled,
        label: tooltip,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: enabled ? onTap : null,
            borderRadius: BorderRadius.circular(20),
            child: Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: enabled
                    ? AppColors.surface
                    : AppColors.surface.withValues(alpha: 0.4),
                border: Border.all(
                  color: enabled
                      ? AppColors.surfaceBorder
                      : AppColors.surfaceBorder.withValues(alpha: 0.4),
                  width: 1,
                ),
                boxShadow: enabled
                    ? [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.03),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : null,
              ),
              child: Icon(
                icon,
                size: 22,
                color: enabled
                    ? AppColors.onSurfaceStrong
                    : AppColors.onSurfaceMuted.withValues(alpha: 0.35),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
