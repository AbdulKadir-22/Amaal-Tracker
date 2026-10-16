import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../../app/theme/app_colors.dart';
import '../../../../../app/theme/app_spacing.dart';
import '../../../domain/models/quran_progress_summary.dart';
import '../../providers/quran_dhikr_provider.dart';
import 'period_dropdown_label.dart';
import 'quran_dhikr_progress_ring.dart';
import 'quran_dhikr_stat_item.dart';
import 'recent_reading_strip.dart';

/// Card displaying Quran recitation progress, sub-period filter, circular ring,
/// key stats (Pages Today, Current Streak, Juz Completed), and the 7-day Recent Reading strip.
class QuranProgressCard extends StatelessWidget {
  final QuranProgressSummary summary;
  final QuranSubPeriod selectedPeriod;
  final ValueChanged<QuranSubPeriod> onPeriodChanged;

  const QuranProgressCard({
    super.key,
    required this.summary,
    required this.selectedPeriod,
    required this.onPeriodChanged,
  });

  @override
  Widget build(BuildContext context) {
    final hasGoal = summary.pageTarget > 0;
    final bottomText = hasGoal
        ? '${summary.pagesRead} / ${summary.pageTarget}'
        : '${summary.pagesRead}';
    final unitText = hasGoal ? 'Pages' : 'No goal set';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.surfaceBorder.withValues(alpha: 0.8),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Header: "Quran Progress" + Sub-period dropdown
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Quran Progress',
                style: GoogleFonts.playfairDisplay(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.onSurfaceStrong,
                ),
              ),
              PeriodDropdownLabel<QuranSubPeriod>(
                selectedValue: selectedPeriod,
                items: const [
                  QuranSubPeriod.thisWeek,
                  QuranSubPeriod.thisMonth,
                  QuranSubPeriod.thisYear,
                ],
                labelBuilder: (p) {
                  switch (p) {
                    case QuranSubPeriod.thisWeek:
                      return 'This Week';
                    case QuranSubPeriod.thisMonth:
                      return 'This Month';
                    case QuranSubPeriod.thisYear:
                      return 'This Year';
                  }
                },
                onSelected: onPeriodChanged,
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.md),

          // 2. Middle Row: Ring on left, 3 stats on right
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Circular Progress Ring
              QuranDhikrProgressRing(
                ratio: summary.ratio,
                icon: Icons.menu_book_rounded,
                topText: 'Quran',
                bottomText: bottomText,
                unitText: unitText,
                hasGoal: hasGoal,
              ),

              const SizedBox(width: AppSpacing.md),

              // 3 Stat Items Column
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    QuranDhikrStatItem(
                      icon: Icons.menu_book_rounded,
                      iconColor: AppColors.emeraldDeep,
                      iconBgColor: const Color(0xFFE8F5E9),
                      value: '${summary.pagesToday}',
                      label: 'Pages Today',
                    ),
                    const SizedBox(height: AppSpacing.sm + 2),
                    QuranDhikrStatItem(
                      icon: Icons.local_fire_department_rounded,
                      iconColor: AppColors.streakFlame,
                      iconBgColor: const Color(0xFFFFF3E0),
                      value: '${summary.currentStreak} Days',
                      label: 'Current Streak',
                    ),
                    const SizedBox(height: AppSpacing.sm + 2),
                    QuranDhikrStatItem(
                      icon: Icons.layers_rounded,
                      iconColor: AppColors.emeraldDeep,
                      iconBgColor: const Color(0xFFE8F5E9),
                      value: '${summary.juzCompleted} / ${summary.juzTotal}',
                      label: 'Juz Completed',
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.lg),

          // 3. Bottom Strip: Recent Reading
          RecentReadingStrip(days: summary.recentDays),
        ],
      ),
    );
  }
}
