import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../../app/router/route_names.dart';
import '../../../../../app/theme/app_colors.dart';
import '../../../../../app/theme/app_spacing.dart';
import '../../../domain/models/overall_progress_summary.dart';

/// Overall Progress Card on the Overview screen (Page 1 UI).
///
/// Left: Circular ring displaying today's completion percentage.
/// Right: Three stacked stat items:
///   1. Today's Ibadah (completed / countedTotal)
///   2. Current Streak
///   3. Total Ibadah (all-time)
class OverallProgressCard extends StatelessWidget {
  final OverallProgressSummary summary;

  const OverallProgressCard({
    super.key,
    required this.summary,
  });

  @override
  Widget build(BuildContext context) {
    final today = summary.todaySummary;
    final percent = today.completionPercent;
    final percentStr = '${percent.round()}%';
    final completedCount = today.completed;
    final countedTotal = today.countedTotal;

    return Semantics(
      label: 'Overall progress card, $percentStr completed today',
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
            // Header: Title + Chevron navigating to Reports
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Overall Progress',
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.onSurfaceStrong,
                  ),
                ),
                IconButton(
                  icon: const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.onSurfaceMuted,
                    size: 24,
                  ),
                  tooltip: 'View detailed reports',
                  onPressed: () => context.go(RouteNames.reportsPath),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Body: Ring on Left, 3 Stats on Right
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Left: Circular Progress Ring
                SizedBox(
                  width: 120,
                  height: 120,
                  child: RepaintBoundary(
                    child: CustomPaint(
                      painter: _OverviewRingPainter(
                        percent: percent,
                        trackColor: const Color(0xFFE9F3ED),
                        progressColor: AppColors.primaryLight,
                      ),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              percentStr,
                              style: GoogleFonts.inter(
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                                color: AppColors.onSurfaceStrong,
                                height: 1.1,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Completed',
                              style: GoogleFonts.inter(
                                fontSize: 11,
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
                const SizedBox(width: 16),

                // Right: 3 Stacked Stat Rows
                Expanded(
                  child: Column(
                    children: [
                      // Today's Ibadah
                      _buildStatRow(
                        icon: Icons.calendar_today_rounded,
                        iconColor: AppColors.primaryLight,
                        iconBgColor: const Color(0xFFEBF5EE),
                        value: '$completedCount / $countedTotal',
                        label: "Today's Ibadah",
                      ),
                      const SizedBox(height: 10),

                      // Current Streak
                      _buildStatRow(
                        icon: Icons.local_fire_department_rounded,
                        iconColor: const Color(0xFFE76F51),
                        iconBgColor: const Color(0xFFFDEEE9),
                        value: '${summary.streak.currentStreak} Days',
                        label: 'Current Streak',
                      ),
                      const SizedBox(height: 10),

                      // Total Ibadah
                      _buildStatRow(
                        icon: Icons.bar_chart_rounded,
                        iconColor: const Color(0xFF2A9D8F),
                        iconBgColor: const Color(0xFFE6F6F4),
                        value: _formatGrouped(summary.totals.totalCompleted),
                        label: 'Total Ibadah',
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatRow({
    required IconData icon,
    required Color iconColor,
    required Color iconBgColor,
    required String value,
    required String label,
  }) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: iconBgColor,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Center(
            child: Icon(icon, color: iconColor, size: 20),
          ),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.onSurfaceStrong,
              ),
            ),
            Text(
              label,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: AppColors.onSurfaceMuted,
              ),
            ),
          ],
        ),
      ],
    );
  }

  String _formatGrouped(int number) {
    final str = number.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < str.length; i++) {
      if (i > 0 && (str.length - i) % 3 == 0) {
        buffer.write(',');
      }
      buffer.write(str[i]);
    }
    return buffer.toString();
  }
}

class _OverviewRingPainter extends CustomPainter {
  final double percent;
  final Color trackColor;
  final Color progressColor;

  _OverviewRingPainter({
    required this.percent,
    required this.trackColor,
    required this.progressColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final strokeWidth = size.width * 0.11;
    final radius = (size.width - strokeWidth) / 2;

    // Track
    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawCircle(center, radius, trackPaint);

    // Progress Arc
    final clampedRatio = (percent / 100.0).clamp(0.0, 1.0);
    if (clampedRatio > 0.0) {
      final sweepAngle = 2 * math.pi * clampedRatio;
      final progressPaint = Paint()
        ..color = progressColor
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
    }
  }

  @override
  bool shouldRepaint(covariant _OverviewRingPainter oldDelegate) {
    return oldDelegate.percent != percent ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.progressColor != progressColor;
  }
}
