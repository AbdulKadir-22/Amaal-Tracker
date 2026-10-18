import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../app/localization/app_strings_localized.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../constants/enums/app_language.dart';
import '../../domain/models/report_period.dart';
import '../../domain/models/report_summary.dart';
import '../utils/report_formatters.dart';
import 'completion_summary_row.dart';

/// Overview card showing a circular completion rate ring and status breakdown tiles.
///
/// Adapts its title based on the active [period] ("Daily Overview", "Weekly Overview", etc.).
class DailyOverviewCard extends StatelessWidget {
  final ReportPeriod period;
  final ReportSummary summary;

  const DailyOverviewCard({
    super.key,
    required this.period,
    required this.summary,
  });

  @override
  Widget build(BuildContext context) {
    final strings = LocalizedStrings.of(AppLanguage.english);
    final title = ReportFormatters.formatOverviewTitle(period, strings);
    final percent = summary.completionPercent;
    final percentText = ReportFormatters.formatPercent(percent);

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
          // 1. Card Title
          Text(
            title,
            style: GoogleFonts.playfairDisplay(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.onSurfaceStrong,
            ),
          ),

          const SizedBox(height: AppSpacing.md),

          // 2. Ring + Stat Tiles Row
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Circular Progress Ring
              Semantics(
                label: '$percentText completed',
                child: SizedBox(
                  width: 96,
                  height: 96,
                  child: CustomPaint(
                    painter: _OverviewRingPainter(
                      progress: summary.completionRatio,
                      trackColor: const Color(0xFFE8F5E9),
                      startColor: const Color(0xFF4ADE80),
                      endColor: const Color(0xFF16A34A),
                      strokeWidth: 9.0,
                    ),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              percentText,
                              style: GoogleFonts.inter(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: AppColors.onSurfaceStrong,
                                height: 1.1,
                              ),
                            ),
                          ),
                          const SizedBox(height: 1),
                          Text(
                            strings.completed,
                            style: GoogleFonts.inter(
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                              color: AppColors.onSurfaceMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(width: AppSpacing.sm + 4),

              // Three Stat Tiles
              Expanded(
                child: CompletionSummaryRow(
                  completed: summary.completed,
                  missed: summary.missed,
                  skipped: summary.skipped,
                ),
              ),
            ],
          ),

          // 3. Optional Pending Caption
          if (summary.pending > 0) ...[
            const SizedBox(height: AppSpacing.sm + 2),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                const Icon(
                  Icons.schedule_rounded,
                  size: 13,
                  color: AppColors.onSurfaceMuted,
                ),
                const SizedBox(width: 4),
                Text(
                  '${summary.pending} ${strings.pendingToday}',
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: AppColors.onSurfaceMuted,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Custom painter for the gradient completion ring.
class _OverviewRingPainter extends CustomPainter {
  final double progress;
  final Color trackColor;
  final Color startColor;
  final Color endColor;
  final double strokeWidth;

  const _OverviewRingPainter({
    required this.progress,
    required this.trackColor,
    required this.startColor,
    required this.endColor,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    // 1. Background Track
    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);

    // 2. Gradient Arc (if progress > 0)
    if (progress > 0) {
      final sweepAngle = 2 * math.pi * progress.clamp(0.0, 1.0);
      const startAngle = -math.pi / 2;

      final gradientPaint = Paint()
        ..shader = SweepGradient(
          startAngle: 0.0,
          endAngle: 2 * math.pi,
          colors: [startColor, endColor, startColor],
          transform: const GradientRotation(-math.pi / 2),
        ).createShader(Rect.fromCircle(center: center, radius: radius))
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        false,
        gradientPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _OverviewRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.startColor != startColor ||
        oldDelegate.endColor != endColor ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
