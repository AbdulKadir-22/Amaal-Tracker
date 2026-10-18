import 'package:flutter/material.dart';

import '../../../../../app/localization/app_strings_localized.dart';
import '../../../../../app/theme/app_colors.dart';
import '../../../../../app/theme/app_spacing.dart';
import '../../../../../constants/enums/app_language.dart';
import '../../../domain/models/ibadah_progress.dart';
import '../../providers/report_detail_provider.dart';
import '../../utils/report_detail_formatters.dart';
import '../../utils/report_formatters.dart';
import 'report_detail_stat_tile.dart';

/// Renders a responsive 2x2 grid of statistics tiles tailored to the [IbadahType].
///
/// Features:
/// - Category-specific statistics derived safely from [series] and [progress].
/// - Zero division safety and graceful layout on narrow devices.
class ReportDetailStatsSection extends StatelessWidget {
  final IbadahType type;
  final IbadahProgress progress;
  final List<IbadahDailyPoint> series;

  const ReportDetailStatsSection({
    super.key,
    required this.type,
    required this.progress,
    required this.series,
  });

  @override
  Widget build(BuildContext context) {
    final strings = LocalizedStrings.of(AppLanguage.english);

    final tiles = _buildTilesForCategory(strings);

    return Column(
      children: [
        // Row 1 (first 2 tiles)
        Row(
          children: [
            Expanded(child: tiles[0]),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: tiles[1]),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),

        // Row 2 (next 2 tiles)
        Row(
          children: [
            Expanded(child: tiles[2]),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: tiles[3]),
          ],
        ),
      ],
    );
  }

  List<Widget> _buildTilesForCategory(LocalizedStrings strings) {
    final missed = ReportDetailFormatters.totalMissed(series);
    final perfectDays = ReportDetailFormatters.perfectDays(series);
    final bestDay = ReportDetailFormatters.bestDayCount(series);
    final goalMetDays = ReportDetailFormatters.daysGoalMet(series);
    final activeDays = ReportDetailFormatters.daysWithActivity(series);
    final dailyAvg = ReportDetailFormatters.dailyAverage(series);
    final activeAvg = ReportDetailFormatters.averagePerActiveDay(series);

    switch (type) {
      case IbadahType.salah:
        return [
          ReportDetailStatTile(
            icon: Icons.check_circle_outline_rounded,
            iconColor: AppColors.success,
            iconBgColor: AppColors.successBg,
            value: ReportFormatters.formatNumber(progress.completed),
            label: strings.prayersCompleted,
          ),
          ReportDetailStatTile(
            icon: Icons.cancel_outlined,
            iconColor: AppColors.error,
            iconBgColor: AppColors.errorBg,
            value: ReportFormatters.formatNumber(missed),
            label: strings.missed,
          ),
          ReportDetailStatTile(
            icon: Icons.star_outline_rounded,
            iconColor: AppColors.accentGold,
            iconBgColor: AppColors.accentGold.withValues(alpha: 0.14),
            value: ReportFormatters.formatNumber(perfectDays),
            label: strings.perfectDays,
          ),
          ReportDetailStatTile(
            icon: Icons.military_tech_outlined,
            iconColor: AppColors.primaryLight,
            iconBgColor: AppColors.habitBannerIconBg,
            value: '$bestDay / 5',
            label: strings.bestDay,
          ),
        ];

      case IbadahType.quran:
        return [
          ReportDetailStatTile(
            icon: Icons.menu_book_rounded,
            iconColor: AppColors.success,
            iconBgColor: AppColors.successBg,
            value: ReportFormatters.formatNumber(progress.completed),
            label: strings.pagesRead,
          ),
          ReportDetailStatTile(
            icon: Icons.local_fire_department_outlined,
            iconColor: AppColors.streakFlame,
            iconBgColor: AppColors.streakFlame.withValues(alpha: 0.14),
            value: ReportFormatters.formatNumber(goalMetDays),
            label: strings.goalMetDays,
          ),
          ReportDetailStatTile(
            icon: Icons.trending_up_rounded,
            iconColor: AppColors.primaryLight,
            iconBgColor: AppColors.habitBannerIconBg,
            value: activeAvg.toStringAsFixed(1),
            label: strings.averagePerDay,
          ),
          ReportDetailStatTile(
            icon: Icons.star_outline_rounded,
            iconColor: AppColors.accentGold,
            iconBgColor: AppColors.accentGold.withValues(alpha: 0.14),
            value: ReportFormatters.formatNumber(bestDay),
            label: strings.bestDay,
          ),
        ];

      case IbadahType.dhikr:
        return [
          ReportDetailStatTile(
            icon: Icons.flare_rounded,
            iconColor: AppColors.primaryLight,
            iconBgColor: AppColors.habitBannerIconBg,
            value: ReportFormatters.formatNumber(progress.completed),
            label: strings.totalCount,
          ),
          ReportDetailStatTile(
            icon: Icons.trending_up_rounded,
            iconColor: AppColors.success,
            iconBgColor: AppColors.successBg,
            value: dailyAvg.toStringAsFixed(0),
            label: strings.averagePerDay,
          ),
          ReportDetailStatTile(
            icon: Icons.local_fire_department_outlined,
            iconColor: AppColors.streakFlame,
            iconBgColor: AppColors.streakFlame.withValues(alpha: 0.14),
            value: ReportFormatters.formatNumber(goalMetDays),
            label: strings.goalMetDays,
          ),
          ReportDetailStatTile(
            icon: Icons.military_tech_outlined,
            iconColor: AppColors.accentGold,
            iconBgColor: AppColors.accentGold.withValues(alpha: 0.14),
            value: ReportFormatters.formatNumber(bestDay),
            label: strings.bestDay,
          ),
        ];

      case IbadahType.duas:
        return [
          ReportDetailStatTile(
            icon: Icons.front_hand_rounded,
            iconColor: AppColors.primaryLight,
            iconBgColor: AppColors.habitBannerIconBg,
            value: ReportFormatters.formatNumber(progress.completed),
            label: strings.completed,
          ),
          ReportDetailStatTile(
            icon: Icons.calendar_today_outlined,
            iconColor: AppColors.success,
            iconBgColor: AppColors.successBg,
            value: ReportFormatters.formatNumber(activeDays),
            label: strings.activeDays,
          ),
          ReportDetailStatTile(
            icon: Icons.flag_outlined,
            iconColor: AppColors.accentGold,
            iconBgColor: AppColors.accentGold.withValues(alpha: 0.14),
            value: progress.hasTarget
                ? ReportFormatters.formatNumber(progress.target)
                : strings.noGoal,
            label: strings.targetGoal,
          ),
          ReportDetailStatTile(
            icon: Icons.pie_chart_outline_rounded,
            iconColor: AppColors.primaryLight,
            iconBgColor: AppColors.habitBannerIconBg,
            value: '${progress.percent.round()}%',
            label: strings.completionTrend,
          ),
        ];

      case IbadahType.habits:
        return [
          ReportDetailStatTile(
            icon: Icons.check_circle_outline_rounded,
            iconColor: AppColors.success,
            iconBgColor: AppColors.successBg,
            value: ReportFormatters.formatNumber(progress.completed),
            label: strings.habitsCompleted,
          ),
          ReportDetailStatTile(
            icon: Icons.cancel_outlined,
            iconColor: AppColors.error,
            iconBgColor: AppColors.errorBg,
            value: ReportFormatters.formatNumber(missed),
            label: strings.missed,
          ),
          ReportDetailStatTile(
            icon: Icons.star_outline_rounded,
            iconColor: AppColors.accentGold,
            iconBgColor: AppColors.accentGold.withValues(alpha: 0.14),
            value: ReportFormatters.formatNumber(perfectDays),
            label: strings.perfectDays,
          ),
          ReportDetailStatTile(
            icon: Icons.spa_outlined,
            iconColor: AppColors.primaryLight,
            iconBgColor: AppColors.habitBannerIconBg,
            value: ReportFormatters.formatNumber(activeDays),
            label: strings.activeDays,
          ),
        ];
    }
  }
}
