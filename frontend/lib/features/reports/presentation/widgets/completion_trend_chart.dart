import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../app/localization/app_strings_localized.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../constants/enums/app_language.dart';
import '../../domain/models/completion_trend_point.dart';
import '../../domain/models/report_period.dart';
import '../utils/report_formatters.dart';

/// Completion Trend chart displaying discrete bucketed bars with ghost tracks.
///
/// Features:
/// - Adapts to daily/weekly (7 bars), monthly (28-31 bars), and yearly (12 bars).
/// - Current bucket is visually emphasized with darker primary accent.
/// - Zero-total buckets are rendered as muted flat stubs (never false failures).
/// - Wrapped in a [RepaintBoundary] for performance.
/// - Interactive touch feedback with a tooltip showing exact stats on tap.
class CompletionTrendChart extends StatefulWidget {
  final List<CompletionTrendPoint> points;
  final ReportPeriod period;
  final String? title;

  const CompletionTrendChart({
    super.key,
    required this.points,
    required this.period,
    this.title,
  });

  @override
  State<CompletionTrendChart> createState() => _CompletionTrendChartState();
}

class _CompletionTrendChartState extends State<CompletionTrendChart> {
  int? _touchedIndex;

  @override
  Widget build(BuildContext context) {
    final strings = LocalizedStrings.of(AppLanguage.english);
    final trailingText = ReportFormatters.formatTrendTrailingLabel(
      widget.period,
      strings,
    );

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
          // 1. Chart Header: "Completion Trend" + Trailing Filter Indicator
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                widget.title ?? strings.completionTrend,
                style: GoogleFonts.playfairDisplay(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.onSurfaceStrong,
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    trailingText,
                    style: GoogleFonts.inter(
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
            ],
          ),

          const SizedBox(height: AppSpacing.sm),

          // 2. Interactive Touch Tooltip / Info Banner
          if (_touchedIndex != null &&
              _touchedIndex! >= 0 &&
              _touchedIndex! < widget.points.length)
            _buildTouchTooltip(widget.points[_touchedIndex!])
          else
            const SizedBox(height: 24),

          const SizedBox(height: 8),

          // 3. Bars Canvas wrapped in RepaintBoundary
          RepaintBoundary(
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.0, end: 1.0),
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeOutCubic,
              builder: (context, animValue, child) {
                return LayoutBuilder(
                  builder: (context, constraints) {
                    final width = constraints.maxWidth;
                    const height = 150.0;

                    return GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTapDown: (details) {
                        _handleTouch(details.localPosition.dx, width);
                      },
                      onPanUpdate: (details) {
                        _handleTouch(details.localPosition.dx, width);
                      },
                      child: CustomPaint(
                        size: Size(width, height),
                        painter: _TrendChartPainter(
                          points: widget.points,
                          period: widget.period,
                          animProgress: animValue,
                          touchedIndex: _touchedIndex,
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTouchTooltip(CompletionTrendPoint point) {
    final dateStr =
        '${point.periodStart.day} ${ReportFormatters.monthShortName(point.periodStart.month)}';
    final percentStr = ReportFormatters.formatPercent(point.percent);
    final countStr = '${point.completed} / ${point.total}';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.primaryDark,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$dateStr: ',
            style: GoogleFonts.inter(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          Text(
            point.total > 0 ? '$percentStr ($countStr)' : 'No activity',
            style: GoogleFonts.inter(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: point.total > 0
                  ? AppColors.accentGold
                  : Colors.white.withValues(alpha: 0.7),
            ),
          ),
        ],
      ),
    );
  }

  void _handleTouch(double touchX, double totalWidth) {
    if (widget.points.isEmpty) return;
    final count = widget.points.length;
    final slotWidth = totalWidth / count;
    final index = (touchX / slotWidth).floor().clamp(0, count - 1);
    setState(() {
      _touchedIndex = index;
    });
  }
}

class _TrendChartPainter extends CustomPainter {
  final List<CompletionTrendPoint> points;
  final ReportPeriod period;
  final double animProgress;
  final int? touchedIndex;

  _TrendChartPainter({
    required this.points,
    required this.period,
    required this.animProgress,
    this.touchedIndex,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;

    final count = points.length;
    const topLabelHeight = 18.0;
    const bottomLabelHeight = 22.0;
    final chartAreaHeight = size.height - topLabelHeight - bottomLabelHeight;
    final slotWidth = size.width / count;

    // Determine bar width per period
    final double barWidth = switch (period) {
      ReportPeriod.daily || ReportPeriod.weekly => math.min(slotWidth * 0.58, 30.0),
      ReportPeriod.yearly => math.min(slotWidth * 0.62, 20.0),
      ReportPeriod.monthly => math.max(slotWidth * 0.68, 4.0),
    };

    final isMonthly = period == ReportPeriod.monthly;

    final textPainter = TextPainter(textDirection: TextDirection.ltr);

    for (int i = 0; i < count; i++) {
      final point = points[i];
      final centerX = slotWidth * i + (slotWidth / 2);
      final isSelected = touchedIndex == i;

      // ── 1. Ghost Track Bar (100% background) ──
      final trackRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(
          centerX - barWidth / 2,
          topLabelHeight,
          barWidth,
          chartAreaHeight,
        ),
        Radius.circular(barWidth / 2),
      );

      final trackPaint = Paint()
        ..color = isSelected
            ? const Color(0xFFDCFCE7)
            : const Color(0xFFE8F5E9)
        ..style = PaintingStyle.fill;

      canvas.drawRRect(trackRect, trackPaint);

      // ── 2. Filled Progress Bar ──
      final double fillHeight;
      final Color fillColor;

      if (point.total == 0) {
        // Zero tracked activity: flat stub, muted
        fillHeight = 3.5;
        fillColor = const Color(0xFFCBD5E1);
      } else {
        final ratio = (point.percent / 100.0).clamp(0.0, 1.0);
        fillHeight = math.max(chartAreaHeight * ratio * animProgress, 3.5);

        if (point.isCurrentBucket) {
          fillColor = AppColors.primaryDark; // Highlight current bucket
        } else if (isSelected) {
          fillColor = AppColors.primaryMedium;
        } else {
          fillColor = const Color(0xFF16A34A);
        }
      }

      final fillRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(
          centerX - barWidth / 2,
          topLabelHeight + (chartAreaHeight - fillHeight),
          barWidth,
          fillHeight,
        ),
        Radius.circular(barWidth / 2),
      );

      final fillPaint = Paint()
        ..color = fillColor
        ..style = PaintingStyle.fill;

      canvas.drawRRect(fillRect, fillPaint);

      // ── 3. Top Percent Label (Omitted on monthly to prevent crowding) ──
      if (!isMonthly) {
        final String topLabelText = point.total == 0
            ? '—'
            : '${(point.percent * animProgress).round()}%';

        textPainter.text = TextSpan(
          text: topLabelText,
          style: GoogleFonts.inter(
            fontSize: count <= 7 ? 10 : 8.5,
            fontWeight: point.isCurrentBucket ? FontWeight.w700 : FontWeight.w600,
            color: point.total == 0
                ? AppColors.onSurfaceMuted.withValues(alpha: 0.6)
                : (point.isCurrentBucket
                    ? AppColors.primaryDark
                    : AppColors.onSurfaceMuted),
          ),
        );
        textPainter.layout();
        textPainter.paint(
          canvas,
          Offset(centerX - textPainter.width / 2, topLabelHeight - textPainter.height - 2),
        );
      }

      // ── 4. Bottom X-Axis Label ──
      bool showXLabel = true;
      if (isMonthly) {
        // Show only day 1 and every 5th day, plus last day
        final day = point.periodStart.day;
        showXLabel = day == 1 || day % 5 == 0 || i == count - 1;
      }

      if (showXLabel) {
        final xLabel = ReportFormatters.formatTrendBucketXLabel(point, period);
        textPainter.text = TextSpan(
          text: xLabel,
          style: GoogleFonts.inter(
            fontSize: isMonthly ? 9 : 10.5,
            fontWeight: point.isCurrentBucket ? FontWeight.w700 : FontWeight.w500,
            color: point.isCurrentBucket
                ? AppColors.primaryDark
                : AppColors.onSurfaceMuted,
          ),
        );
        textPainter.layout();
        textPainter.paint(
          canvas,
          Offset(
            centerX - textPainter.width / 2,
            topLabelHeight + chartAreaHeight + 6,
          ),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _TrendChartPainter oldDelegate) {
    return oldDelegate.animProgress != animProgress ||
        oldDelegate.touchedIndex != touchedIndex ||
        oldDelegate.points != points ||
        oldDelegate.period != period;
  }
}
