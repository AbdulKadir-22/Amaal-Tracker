import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../../app/localization/app_strings_localized.dart';
import '../../../../../app/theme/app_colors.dart';
import '../../../../../app/theme/app_spacing.dart';
import '../../../../../constants/enums/app_language.dart';
import '../../../domain/models/ibadah_progress.dart';
import '../../../domain/models/report_period.dart';
import '../../providers/report_detail_provider.dart';
import 'report_detail_history_item.dart';

/// Activity History list for Report Detail screen.
///
/// Features:
/// - Newest days first.
/// - In monthly/yearly periods, skips zero-activity days to avoid hundreds of empty rows.
/// - Displays initial 7 items with an expandable "Show More / Show Less" toggle.
/// - Minimum 48dp tap target on buttons.
class ReportDetailHistorySection extends StatefulWidget {
  final List<IbadahDailyPoint> series;
  final IbadahUnit unit;
  final ReportPeriod period;
  final DateTime today;

  const ReportDetailHistorySection({
    super.key,
    required this.series,
    required this.unit,
    required this.period,
    required this.today,
  });

  @override
  State<ReportDetailHistorySection> createState() => _ReportDetailHistorySectionState();
}

class _ReportDetailHistorySectionState extends State<ReportDetailHistorySection> {
  bool _isExpanded = false;
  static const int _initialLimit = 7;

  @override
  Widget build(BuildContext context) {
    final strings = LocalizedStrings.of(AppLanguage.english);

    // Newest first
    var sorted = widget.series.reversed.toList();

    // For yearly and monthly, filter out completely blank days (0 completed & 0 target)
    if (widget.period == ReportPeriod.yearly || widget.period == ReportPeriod.monthly) {
      final activeOnly = sorted.where((p) => p.completed > 0 || p.target > 0).toList();
      if (activeOnly.isNotEmpty) {
        sorted = activeOnly;
      }
    }

    final hasMore = sorted.length > _initialLimit;
    final visibleItems = _isExpanded || !hasMore
        ? sorted
        : sorted.take(_initialLimit).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Header: "Activity History"
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              strings.activityHistory,
              style: GoogleFonts.playfairDisplay(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.onSurfaceStrong,
              ),
            ),
            if (sorted.isNotEmpty)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.habitBannerIconBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${sorted.length} entries',
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryLight,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),

        // History items list or empty message
        if (visibleItems.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: AppColors.surfaceBorder.withValues(alpha: 0.6),
                width: 1,
              ),
            ),
            child: Center(
              child: Text(
                strings.noHistoryFound,
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 13,
                  fontWeight: FontWeight.w400,
                  color: AppColors.onSurfaceMuted,
                ),
              ),
            ),
          )
        else ...[
          for (final point in visibleItems)
            ReportDetailHistoryItem(
              point: point,
              unit: widget.unit,
              today: widget.today,
            ),

          // Show More / Show Less Button
          if (hasMore)
            Center(
              child: TextButton.icon(
                onPressed: () {
                  setState(() {
                    _isExpanded = !_isExpanded;
                  });
                },
                icon: Icon(
                  _isExpanded
                      ? Icons.keyboard_arrow_up_rounded
                      : Icons.keyboard_arrow_down_rounded,
                  color: AppColors.primaryLight,
                  size: 20,
                ),
                label: Text(
                  _isExpanded ? strings.showLess : strings.showMore,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryLight,
                  ),
                ),
                style: TextButton.styleFrom(
                  minimumSize: const Size(120, 48),
                ),
              ),
            ),
        ],
      ],
    );
  }
}
