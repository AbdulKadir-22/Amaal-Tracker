import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../../app/theme/app_colors.dart';
import '../../../../../app/theme/app_spacing.dart';
import '../../../domain/models/dhikr_progress_summary.dart';
import '../../providers/quran_dhikr_provider.dart';
import 'dhikr_daily_count_chart.dart';
import 'period_dropdown_label.dart';
import 'quran_dhikr_progress_ring.dart';
import 'quran_dhikr_stat_item.dart';

/// Card displaying Dhikr remembrance progress, sub-period filter, circular ring,
/// key stats (Today's Count, Current Streak, Total Count), and the 7-day daily count chart.
class DhikrProgressCard extends StatelessWidget {
  final DhikrProgressSummary summary;
  final DhikrSubPeriod selectedPeriod;
  final ValueChanged<DhikrSubPeriod> onPeriodChanged;
  final DateTime today;

  const DhikrProgressCard({
    super.key,
    required this.summary,
    required this.selectedPeriod,
    required this.onPeriodChanged,
    required this.today,
  });

  @override
  Widget build(BuildContext context) {
    final hasGoal = summary.countTarget > 0;
    final bottomText = hasGoal
        ? '${_formatCount(summary.countInPeriod)} / ${_formatCount(summary.countTarget)}'
        : _formatCount(summary.countInPeriod);
    final unitText = hasGoal ? 'Count' : 'No goal set';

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
          // 1. Header: "Dhikr Progress" + Sub-period dropdown
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Dhikr Progress',
                style: GoogleFonts.playfairDisplay(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.onSurfaceStrong,
                ),
              ),
              PeriodDropdownLabel<DhikrSubPeriod>(
                selectedValue: selectedPeriod,
                items: const [
                  DhikrSubPeriod.today,
                  DhikrSubPeriod.thisWeek,
                  DhikrSubPeriod.thisMonth,
                ],
                labelBuilder: (p) {
                  switch (p) {
                    case DhikrSubPeriod.today:
                      return 'Today';
                    case DhikrSubPeriod.thisWeek:
                      return 'This Week';
                    case DhikrSubPeriod.thisMonth:
                      return 'This Month';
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
                icon: Icons.radio_button_checked_rounded,
                topText: 'Dhikr',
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
                      icon: Icons.today_outlined,
                      iconColor: AppColors.emeraldDeep,
                      iconBgColor: const Color(0xFFE8F5E9),
                      value: _formatCount(summary.todayCount),
                      label: "Today's Count",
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
                      icon: Icons.all_inclusive_rounded,
                      iconColor: AppColors.emeraldDeep,
                      iconBgColor: const Color(0xFFE8F5E9),
                      value: _formatCount(summary.totalCount),
                      label: 'Total Count',
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.lg),

          // 3. Bottom: Daily Count Chart (always last 7 days ending today)
          DhikrDailyCountChart(
            last7Days: summary.last7Days,
            dailyGoal: hasGoal && selectedPeriod == DhikrSubPeriod.today
                ? summary.countTarget
                : (hasGoal && selectedPeriod == DhikrSubPeriod.thisWeek ? summary.countTarget ~/ 7 : 0),
            today: today,
          ),
        ],
      ),
    );
  }

  static String _formatCount(int number) {
    if (number < 1000) return '$number';
    final str = number.toString();
    final buffer = StringBuffer();
    final len = str.length;
    for (int i = 0; i < len; i++) {
      if (i > 0 && (len - i) % 3 == 0) {
        buffer.write(',');
      }
      buffer.write(str[i]);
    }
    return buffer.toString();
  }
}
