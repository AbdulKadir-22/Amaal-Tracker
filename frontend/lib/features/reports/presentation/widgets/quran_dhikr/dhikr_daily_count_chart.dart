import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../../app/theme/app_colors.dart';
import '../../../../../app/theme/app_spacing.dart';
import '../../../domain/models/daily_dhikr_count.dart';

/// 7-day bar chart displaying daily dhikr counts with Y-axis ticks, bar value labels,
/// and contextual bar coloring based on daily target or relative best day.
///
/// NOTE: As specified in the design and written requirements, this chart ALWAYS displays
/// the last 7 days ending today regardless of the active sub-period dropdown (which
/// only affects the hero progress ring).
class DhikrDailyCountChart extends StatelessWidget {
  final List<DailyDhikrCount> last7Days;
  final int dailyGoal;
  final DateTime today;

  const DhikrDailyCountChart({
    super.key,
    required this.last7Days,
    this.dailyGoal = 0,
    required this.today,
  });

  @override
  Widget build(BuildContext context) {
    final rawMax = last7Days.isEmpty
        ? 0
        : last7Days.map((d) => d.count).fold(0, math.max);
    final targetToConsider = math.max(rawMax, dailyGoal);
    final maxTick = _computeMaxTick(targetToConsider);

    final ticks = [
      maxTick,
      (maxTick * 0.75).round(),
      (maxTick * 0.50).round(),
      (maxTick * 0.25).round(),
      0,
    ];

    return RepaintBoundary(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title
          Text(
            'Daily Count (Last 7 Days)',
            style: GoogleFonts.inter(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.onSurfaceStrong,
            ),
          ),

          const SizedBox(height: AppSpacing.md),

          // Chart Area: Left Y-axis ticks + Right Bars Canvas
          SizedBox(
            height: 170,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Left Y-axis ticks
                SizedBox(
                  width: 36,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      for (final tick in ticks)
                        Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerRight,
                            child: Text(
                              '$tick',
                              maxLines: 1,
                              softWrap: false,
                              style: GoogleFonts.inter(
                                fontSize: 10,
                                fontWeight: FontWeight.w500,
                                color: AppColors.onSurfaceMuted,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),

                // Bars with Grid
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final chartHeight = constraints.maxHeight - 20; // reserve 20 for bottom labels
                      return Stack(
                        children: [
                          // Horizontal grid lines
                          Positioned.fill(
                            bottom: 20,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                for (int i = 0; i < ticks.length; i++)
                                  Container(
                                    height: 1,
                                    color: AppColors.surfaceBorder.withValues(alpha: 0.5),
                                  ),
                              ],
                            ),
                          ),

                          // Bars row
                          Positioned.fill(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                for (int i = 0; i < last7Days.length; i++) ...[
                                  if (i > 0) const SizedBox(width: 4),
                                  Expanded(
                                    child: _buildBarColumn(
                                      day: last7Days[i],
                                      maxTick: maxTick,
                                      chartHeight: chartHeight,
                                      isHighest: rawMax > 0 && last7Days[i].count == rawMax,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBarColumn({
    required DailyDhikrCount day,
    required int maxTick,
    required double chartHeight,
    required bool isHighest,
  }) {
    final isToday = day.date.year == today.year &&
        day.date.month == today.month &&
        day.date.day == today.day;

    final ratio = maxTick > 0 ? (day.count / maxTick).clamp(0.0, 1.0) : 0.0;
    final barHeight = math.max(4.0, ratio * (chartHeight - 24));

    // Color rule:
    // If dailyGoal > 0: count >= dailyGoal is dark green, else lighter green.
    // If dailyGoal <= 0: highest is dark green, others lighter green.
    final Color barColor;
    if (day.count == 0) {
      barColor = const Color(0xFFE8F5E9);
    } else if (dailyGoal > 0) {
      barColor = day.count >= dailyGoal
          ? AppColors.emeraldDeep
          : const Color(0xFF81C784);
    } else {
      barColor = isHighest
          ? AppColors.emeraldDeep
          : const Color(0xFF81C784);
    }

    final weekdayLabel = _formatWeekday(day.date.weekday);

    return Semantics(
      label: '$weekdayLabel: ${day.count} dhikr count${isToday ? ' (Today)' : ''}',
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          // Value label directly above bar
          SizedBox(
            height: 14,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '${day.count}',
                style: GoogleFonts.inter(
                  fontSize: 10,
                  fontWeight: isHighest || isToday ? FontWeight.w700 : FontWeight.w500,
                  color: isHighest || isToday
                      ? AppColors.onSurfaceStrong
                      : AppColors.textSecondary,
                ),
              ),
            ),
          ),

          const SizedBox(height: 2),

          // Bar Container
          Container(
            height: barHeight,
            width: double.infinity,
            decoration: BoxDecoration(
              color: barColor,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
              border: isToday
                  ? Border.all(
                      color: AppColors.emeraldDeep,
                      width: 1.5,
                    )
                  : null,
            ),
          ),

          const SizedBox(height: 4),

          // Weekday label
          SizedBox(
            height: 16,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                weekdayLabel,
                style: GoogleFonts.inter(
                  fontSize: 10,
                  fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
                  color: isToday ? AppColors.emeraldDeep : AppColors.textSecondary,
                ),
                maxLines: 1,
              ),
            ),
          ),
        ],
      ),
    );
  }

  static int _computeMaxTick(int rawMax) {
    if (rawMax <= 0) return 100;
    if (rawMax <= 50) return 50;
    if (rawMax <= 100) return 100;
    if (rawMax <= 200) return 200;
    if (rawMax <= 400) return ((rawMax + 99) ~/ 100) * 100;
    if (rawMax <= 1000) return ((rawMax + 199) ~/ 200) * 200;
    if (rawMax <= 5000) return ((rawMax + 499) ~/ 500) * 500;
    return ((rawMax + 999) ~/ 1000) * 1000;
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
