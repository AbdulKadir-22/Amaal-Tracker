import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../../app/router/route_names.dart';
import '../../../../../app/theme/app_colors.dart';
import '../../../../../app/theme/app_spacing.dart';
import '../../../domain/models/day_status.dart';
import '../../../domain/models/overall_progress_summary.dart';
import '../../../domain/models/report_period.dart';
import '../../providers/report_period_provider.dart';

/// "This Week" card on the Overview screen (Page 1 UI).
///
/// Displays:
/// - Header: "This Week" and clickable trailing link "X of 7 days completed >".
/// - A horizontal 7-day strip (Mon to Sun):
///   - Completed days: Solid green circle with white checkmark.
///   - Partial days: Half-filled green progress ring.
///   - Empty/future days: Empty subtle circular track.
///   - Today visually accented.
/// - Tapping any day opens Reports in daily mode for that date.
class ThisWeekCard extends ConsumerWidget {
  final OverallProgressSummary summary;

  const ThisWeekCard({
    super.key,
    required this.summary,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final completedCount = summary.completedDaysThisWeek;
    final days = summary.thisWeekDays;

    return Semantics(
      label: 'This week progress, $completedCount of 7 days completed',
      child: Container(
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
            // Header Row: Title on Left, Link on Right
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'This Week',
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.onSurfaceStrong,
                  ),
                ),
                InkWell(
                  onTap: () {
                    ref.read(reportPeriodProvider.notifier).setPeriod(ReportPeriod.weekly);
                    context.go(RouteNames.reportsPath);
                  },
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '$completedCount of 7 days completed',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primaryLight,
                          ),
                        ),
                        const SizedBox(width: 2),
                        const Icon(
                          Icons.chevron_right_rounded,
                          size: 16,
                          color: AppColors.primaryLight,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // 7-Day Horizontal Strip
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: days.map((day) {
                return _buildDayItem(context, ref, day);
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDayItem(BuildContext context, WidgetRef ref, DayStatus day) {
    const weekdayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final weekdayLabel = weekdayNames[(day.date.weekday - 1).clamp(0, 6)];

    return Semantics(
      label: '$weekdayLabel, ${day.state.name}',
      button: true,
      child: InkWell(
        onTap: () {
          ref.read(reportPeriodProvider.notifier).setPeriod(ReportPeriod.daily);
          ref.read(reportPeriodProvider.notifier).setAnchor(day.date);
          context.go(RouteNames.reportsPath);
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Day Indicator Circle
              _buildCircleIndicator(day),
              const SizedBox(height: 8),

              // Weekday Label
              Text(
                weekdayLabel,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11.5,
                  fontWeight: day.isToday ? FontWeight.w700 : FontWeight.w500,
                  color: day.isToday ? AppColors.primaryLight : AppColors.onSurfaceMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCircleIndicator(DayStatus day) {
    const size = 36.0;

    switch (day.state) {
      case DayCompletionState.complete:
        return Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: AppColors.primaryLight,
            shape: BoxShape.circle,
            border: day.isToday
                ? Border.all(color: const Color(0xFFD4AF37), width: 2)
                : null,
            boxShadow: const [
              BoxShadow(
                color: Color(0x1F0E6343),
                blurRadius: 4,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: const Center(
            child: Icon(
              Icons.check_rounded,
              color: Colors.white,
              size: 20,
            ),
          ),
        );

      case DayCompletionState.partial:
        return SizedBox(
          width: size,
          height: size,
          child: CustomPaint(
            painter: _PartialDayRingPainter(
              ratio: day.completionPercent / 100.0,
              isToday: day.isToday,
            ),
          ),
        );

      case DayCompletionState.none:
      case DayCompletionState.empty:
        return Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: day.isToday ? AppColors.primaryLight : const Color(0xFFDCE6E0),
              width: day.isToday ? 2 : 1.5,
            ),
          ),
        );
    }
  }
}

class _PartialDayRingPainter extends CustomPainter {
  final double ratio;
  final bool isToday;

  _PartialDayRingPainter({
    required this.ratio,
    required this.isToday,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final strokeWidth = size.width * 0.15;
    final radius = (size.width - strokeWidth) / 2;

    // Track
    final trackPaint = Paint()
      ..color = const Color(0xFFE4EDE7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawCircle(center, radius, trackPaint);

    // Partial Arc
    final clampedRatio = ratio > 0 ? ratio.clamp(0.1, 0.95) : 0.5;
    final sweepAngle = 2 * math.pi * clampedRatio;

    final progressPaint = Paint()
      ..color = AppColors.primaryLight
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      sweepAngle,
      false,
      progressPaint,
    );

    if (isToday) {
      final borderPaint = Paint()
        ..color = const Color(0xFFD4AF37)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2;
      canvas.drawCircle(center, size.width / 2 - 0.6, borderPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _PartialDayRingPainter oldDelegate) {
    return oldDelegate.ratio != ratio || oldDelegate.isToday != isToday;
  }
}
