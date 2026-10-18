import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../../app/localization/app_strings_localized.dart';
import '../../../../../app/theme/app_colors.dart';
import '../../../../../app/theme/app_spacing.dart';
import '../../../../../constants/enums/app_language.dart';
import '../../../domain/models/ibadah_progress.dart';
import '../../../domain/models/report_period.dart';
import '../../utils/report_detail_formatters.dart';
import '../../utils/report_formatters.dart';

/// Hero summary card for Report Detail screen.
///
/// Displays:
/// - Circular gradient progress ring (left).
/// - Period-adaptive category headline (top).
/// - Completed vs Target breakdown with unit (right).
/// - Safe handling for categories without a goal target (no 0% failure ring).
/// - Visual clamping to 100% for over-achievement while preserving raw numbers.
class ReportDetailPeriodSummaryCard extends StatelessWidget {
  final IbadahType type;
  final ReportPeriod period;
  final IbadahProgress progress;

  const ReportDetailPeriodSummaryCard({
    super.key,
    required this.type,
    required this.period,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    final strings = LocalizedStrings.of(AppLanguage.english);

    final title = ReportDetailFormatters.resolvePeriodSummaryTitle(
      type,
      period,
      strings,
    );
    final unitStr = ReportDetailFormatters.formatUnit(progress.unit, strings);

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
          // 1. Card Header: Category & Period Title
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: GoogleFonts.playfairDisplay(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.onSurfaceStrong,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.habitBannerIconBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  ReportFormatters.formatNumber(progress.completed),
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryLight,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),

          // 2. Ring + Right Stat Stack
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Left: Progress Ring
              _buildProgressRing(strings),
              const SizedBox(width: AppSpacing.md),

              // Right: Target breakdown
              Expanded(
                child: progress.hasTarget
                    ? _buildTargetBreakdown(unitStr, strings)
                    : _buildNoTargetMessage(unitStr, strings),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProgressRing(LocalizedStrings strings) {
    final ratio = progress.ratio; // 0.0 to 1.0 (clamped)
    final percentVal = progress.percent; // 0.0 to 100.0 (clamped)
    final percentStr = ReportFormatters.formatPercent(percentVal);

    return Semantics(
      label: progress.hasTarget
          ? '$percentStr ${strings.completed}'
          : '${progress.completed} ${strings.completed}',
      child: SizedBox(
        width: 104,
        height: 104,
        child: Stack(
          alignment: Alignment.center,
          children: [
            CustomPaint(
              size: const Size(104, 104),
              painter: _DetailRingPainter(
                progressRatio: progress.hasTarget ? ratio : 1.0,
                isMuted: !progress.hasTarget,
              ),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (progress.hasTarget) ...[
                  Text(
                    percentStr,
                    style: GoogleFonts.inter(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AppColors.onSurfaceStrong,
                      letterSpacing: -0.5,
                    ),
                  ),
                  Text(
                    strings.completed,
                    style: GoogleFonts.inter(
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                      color: AppColors.onSurfaceMuted,
                    ),
                  ),
                ] else ...[
                  Icon(
                    _resolveCategoryIcon(type),
                    size: 26,
                    color: AppColors.primaryLight,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    strings.noGoal,
                    style: GoogleFonts.inter(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: AppColors.onSurfaceMuted,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTargetBreakdown(String unitStr, LocalizedStrings strings) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Ratio Headline: "4 / 5 prayers"
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                '${ReportFormatters.formatNumber(progress.completed)} / ${ReportFormatters.formatNumber(progress.target)}',
                style: GoogleFonts.inter(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: AppColors.onSurfaceStrong,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                unitStr,
                style: GoogleFonts.inter(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppColors.onSurfaceMuted,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),

        // Completed row
        _buildStatItem(
          icon: Icons.check_circle_rounded,
          iconColor: AppColors.success,
          bgColor: AppColors.successBg,
          label: strings.completed,
          count: progress.completed,
        ),
        const SizedBox(height: 6),

        // Target row
        _buildStatItem(
          icon: Icons.flag_rounded,
          iconColor: AppColors.primaryLight,
          bgColor: AppColors.habitBannerIconBg,
          label: strings.targetGoal,
          count: progress.target,
        ),
      ],
    );
  }

  Widget _buildNoTargetMessage(String unitStr, LocalizedStrings strings) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                ReportFormatters.formatNumber(progress.completed),
                style: GoogleFonts.inter(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: AppColors.onSurfaceStrong,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                unitStr,
                style: GoogleFonts.inter(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppColors.onSurfaceMuted,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          strings.noGoalSetBanner,
          style: GoogleFonts.inter(
            fontSize: 12,
            fontWeight: FontWeight.w400,
            color: AppColors.onSurfaceMuted,
            height: 1.3,
          ),
        ),
      ],
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required Color iconColor,
    required Color bgColor,
    required String label,
    required int count,
  }) {
    return Row(
      children: [
        Container(
          width: 22,
          height: 22,
          decoration: BoxDecoration(
            color: bgColor,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Icon(
              icon,
              size: 13,
              color: iconColor,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppColors.onSurfaceMuted,
            ),
          ),
        ),
        Text(
          ReportFormatters.formatNumber(count),
          style: GoogleFonts.inter(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppColors.onSurfaceStrong,
          ),
        ),
      ],
    );
  }

  IconData _resolveCategoryIcon(IbadahType type) {
    switch (type) {
      case IbadahType.salah:
        return Icons.mosque_rounded;
      case IbadahType.quran:
        return Icons.menu_book_rounded;
      case IbadahType.dhikr:
        return Icons.flare_rounded;
      case IbadahType.duas:
        return Icons.front_hand_rounded;
      case IbadahType.habits:
        return Icons.spa_rounded;
    }
  }
}

class _DetailRingPainter extends CustomPainter {
  final double progressRatio;
  final bool isMuted;

  _DetailRingPainter({
    required this.progressRatio,
    this.isMuted = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final strokeWidth = size.width * 0.11;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    // Track
    final trackPaint = Paint()
      ..color = AppColors.progressTrack
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);

    if (progressRatio <= 0.0) return;

    // Active Arc
    final sweepAngle = 2 * math.pi * progressRatio.clamp(0.0, 1.0);
    const startAngle = -math.pi / 2;

    final arcPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    if (isMuted) {
      arcPaint.color = AppColors.primaryLight.withValues(alpha: 0.3);
    } else {
      arcPaint.shader = const LinearGradient(
        colors: [
          Color(0xFF2D5A43),
          Color(0xFF1F3A2B),
        ],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    }

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      arcPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _DetailRingPainter oldDelegate) {
    return oldDelegate.progressRatio != progressRatio ||
        oldDelegate.isMuted != isMuted;
  }
}
