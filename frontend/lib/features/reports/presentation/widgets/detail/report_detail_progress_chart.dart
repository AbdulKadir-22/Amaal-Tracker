import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../../app/localization/app_strings_localized.dart';
import '../../../../../app/theme/app_colors.dart';
import '../../../../../app/theme/app_spacing.dart';
import '../../../../../constants/enums/app_language.dart';
import '../../../domain/models/ibadah_progress.dart';
import '../../../domain/models/report_period.dart';
import '../../providers/report_detail_provider.dart';
import '../../utils/report_detail_formatters.dart';
import '../../utils/report_formatters.dart';
import '../completion_trend_chart.dart';

/// Progress visualization for the Report Detail screen.
///
/// Features:
/// - Daily: Compact "Today" visualization (segmented prayer row for Salah; prominent goal bar for Quran/Dhikr/Habits).
/// - Weekly / Monthly / Yearly: Parameterized discrete rounded bar chart using [CompletionTrendChart].
class ReportDetailProgressChart extends StatelessWidget {
  final IbadahType type;
  final ReportPeriod period;
  final IbadahProgress progress;
  final List<IbadahDailyPoint> series;
  final DateTime today;

  const ReportDetailProgressChart({
    super.key,
    required this.type,
    required this.period,
    required this.progress,
    required this.series,
    required this.today,
  });

  @override
  Widget build(BuildContext context) {
    final strings = LocalizedStrings.of(AppLanguage.english);

    if (period == ReportPeriod.daily) {
      return _buildDailyVisualization(strings);
    }

    final points = ReportDetailFormatters.buildTrendPointsForDetail(
      period: period,
      series: series,
      today: today,
      anchorYear: series.isNotEmpty ? series.first.date.year : today.year,
    );

    return CompletionTrendChart(
      points: points,
      period: period,
      title: strings.activityTrend,
    );
  }

  /// Compact "Today" card avoiding a single-bar chart.
  Widget _buildDailyVisualization(LocalizedStrings strings) {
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                strings.activityTrend,
                style: GoogleFonts.playfairDisplay(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.onSurfaceStrong,
                ),
              ),
              Text(
                strings.today,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryLight,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),

          if (type == IbadahType.salah)
            _buildSalahPrayerChips(strings)
          else
            _buildLinearProgressGoalBar(strings),
        ],
      ),
    );
  }

  /// Segmented prayer chips for today's 5 daily prayers.
  Widget _buildSalahPrayerChips(LocalizedStrings strings) {
    final prayers = ['Fajr', 'Dhuhr', 'Asr', 'Maghrib', 'Isha'];
    final completedCount = progress.completed.clamp(0, 5);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(5, (index) {
        final isDone = index < completedCount;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              left: index == 0 ? 0 : 4,
              right: index == 4 ? 0 : 4,
            ),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: isDone ? AppColors.successBg : AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isDone
                      ? AppColors.success.withValues(alpha: 0.3)
                      : AppColors.surfaceBorder,
                  width: 1,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isDone ? Icons.check_circle_rounded : Icons.schedule_rounded,
                    size: 18,
                    color: isDone ? AppColors.success : AppColors.onSurfaceMuted,
                  ),
                  const SizedBox(height: 4),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      prayers[index],
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: isDone
                            ? AppColors.onSurfaceStrong
                            : AppColors.onSurfaceMuted,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }

  /// Linear progress bar with goal marker for Quran/Dhikr/Duas/Habits.
  Widget _buildLinearProgressGoalBar(LocalizedStrings strings) {
    final ratio = progress.ratio;
    final percentStr = ReportFormatters.formatPercent(progress.percent);
    final unitStr = ReportDetailFormatters.formatUnit(progress.unit, strings);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '${ReportFormatters.formatNumber(progress.completed)} $unitStr',
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.onSurfaceStrong,
              ),
            ),
            Text(
              progress.hasTarget
                  ? '$percentStr (Goal: ${ReportFormatters.formatNumber(progress.target)})'
                  : strings.noGoal,
              style: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.primaryLight,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: SizedBox(
            height: 12,
            child: LinearProgressIndicator(
              value: ratio,
              backgroundColor: AppColors.progressTrack,
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primaryLight),
            ),
          ),
        ),
      ],
    );
  }
}
