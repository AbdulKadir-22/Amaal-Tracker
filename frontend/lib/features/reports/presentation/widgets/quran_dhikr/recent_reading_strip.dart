import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../../app/router/route_names.dart';
import '../../../../../app/theme/app_colors.dart';
import '../../../../../app/theme/app_spacing.dart';
import '../../../domain/models/recent_reading_day.dart';
import 'recent_reading_day_chip.dart';

/// Strip displaying the 7 days of the current week with pages read and goal status,
/// plus a "View All >" navigation link to full Quran reading progress.
class RecentReadingStrip extends StatelessWidget {
  final List<RecentReadingDay> days;

  const RecentReadingStrip({
    super.key,
    required this.days,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header Row: "Recent Reading" + "View All >"
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Recent Reading',
              style: GoogleFonts.inter(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.onSurfaceStrong,
              ),
            ),
            Semantics(
              button: true,
              label: 'View all Quran reading history',
              child: InkWell(
                onTap: () => context.push(RouteNames.quranProgressPath),
                borderRadius: BorderRadius.circular(6),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'View All',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primaryMedium,
                        ),
                      ),
                      const SizedBox(width: 2),
                      const Icon(
                        Icons.chevron_right_rounded,
                        size: 16,
                        color: AppColors.primaryMedium,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: AppSpacing.sm),

        // 7 Days Chips
        if (days.isNotEmpty)
          LayoutBuilder(
            builder: (context, constraints) {
              // If width >= 340, fit all 7 chips in an evenly spaced Row
              if (constraints.maxWidth >= 330) {
                return Row(
                  children: [
                    for (int i = 0; i < days.length; i++) ...[
                      if (i > 0) const SizedBox(width: 4),
                      Expanded(
                        child: RecentReadingDayChip(day: days[i]),
                      ),
                    ],
                  ],
                );
              }

              // On very small screens, allow horizontal scrolling to prevent overflow
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: Row(
                  children: [
                    for (int i = 0; i < days.length; i++) ...[
                      if (i > 0) const SizedBox(width: 6),
                      SizedBox(
                        width: 46,
                        child: RecentReadingDayChip(day: days[i]),
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
      ],
    );
  }
}
