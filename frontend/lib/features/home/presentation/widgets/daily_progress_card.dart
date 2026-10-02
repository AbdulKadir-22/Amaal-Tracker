import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';

/// Daily progress card with circular progress indicator,
/// completed/total count, and streak counter.
/// Supports [isRamadanMode] using designer [RamadanColors] palette.
class DailyProgressCard extends StatelessWidget {
  final int completedTasks;
  final int qadhaTasks;
  final int totalTasks;
  final int streakDays;
  final bool isRamadanMode;

  /// True during a menstrual cycle, when Salah is exempt rather than missed —
  /// the count is shown as "—" instead of "0 / 5" so the day does not read as
  /// a failure.
  final bool isPeriodMode;
  final String dailyProgressLabel;
  final String keepGoingLabel;
  final String completeLabel;
  final String streakLabel;
  final String daysLabel;
  final String mashaAllahLabel;

  const DailyProgressCard({
    super.key,
    required this.completedTasks,
    this.qadhaTasks = 0,
    required this.totalTasks,
    required this.streakDays,
    this.isRamadanMode = false,
    this.isPeriodMode = false,
    this.dailyProgressLabel = 'Daily Progress',
    this.keepGoingLabel = 'Keep going',
    this.completeLabel = 'Complete',
    this.streakLabel = 'Streak',
    this.daysLabel = 'Days',
    this.mashaAllahLabel = 'MashaAllah!',
  });

  double get _completedPercent =>
      totalTasks > 0 ? (completedTasks / totalTasks).clamp(0.0, 1.0) : 0.0;
  double get _qadhaPercent =>
      totalTasks > 0 ? (qadhaTasks / totalTasks).clamp(0.0, 1.0) : 0.0;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
      decoration: BoxDecoration(
        color: isRamadanMode ? RamadanColors.cardBackground : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isRamadanMode
              ? RamadanColors.border
              : Colors.transparent,
          width: isRamadanMode ? 1 : 0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // ── Left text ──
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  dailyProgressLabel,
                  style: TextStyle(
                    color: isRamadanMode
                        ? RamadanColors.textPrimary
                        : AppColors.onSurfaceStrong,
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  keepGoingLabel,
                  style: TextStyle(
                    color: isRamadanMode
                        ? RamadanColors.textSecondary
                        : AppColors.onSurfaceMuted,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),

          // ── Center: circular progress ──
          Container(
            width: 58,
            height: 58,
            margin: const EdgeInsets.only(right: 14),
            child: CustomPaint(
              painter: _CircularProgressPainter(
                completedProgress: isPeriodMode ? 1.0 : _completedPercent,
                qadhaProgress: isPeriodMode ? 0.0 : _qadhaPercent,
                progressColor: isPeriodMode
                    ? MenstrualColors.menstrual
                    : isRamadanMode
                        ? RamadanColors.primary
                        : AppColors.emerald,
                qadhaColor: const Color(0xFF2563EB),
                backgroundColor: isRamadanMode
                    ? RamadanColors.cream
                    : AppColors.surfaceMuted,
                strokeWidth: 5.5,
              ),
              child: Center(
                child: Text(
                  isPeriodMode
                      ? '🌸'
                      : '${(_completedPercent * 100).round()}%',
                  style: TextStyle(
                    color: isRamadanMode
                        ? RamadanColors.textPrimary
                        : AppColors.onSurfaceStrong,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ),

          // ── Right: Complete + Streak (Side-by-side) ──
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Complete Block
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    completeLabel,
                    style: TextStyle(
                      color: isRamadanMode
                          ? RamadanColors.textSecondary
                          : AppColors.onSurfaceSubtle,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 3),
                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: isPeriodMode ? '—' : '$completedTasks',
                          style: TextStyle(
                            color: isRamadanMode
                                ? RamadanColors.primary
                                : AppColors.emerald,
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        if (!isPeriodMode)
                          TextSpan(
                            text: ' / $totalTasks',
                            style: TextStyle(
                              color: isRamadanMode
                                  ? RamadanColors.textSecondary
                                  : AppColors.onSurfaceSecondary,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (!isPeriodMode && qadhaTasks > 0) ...[
                    const SizedBox(height: 2),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: const BoxDecoration(
                            color: Color(0xFF2563EB),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '$qadhaTasks Qadha',
                          style: const TextStyle(
                            color: Color(0xFF2563EB),
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),

              // Divider
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Container(
                  width: 1,
                  height: 32,
                  color: isRamadanMode
                      ? RamadanColors.divider
                      : AppColors.surfaceDivider,
                ),
              ),

              // Streak Block
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    streakLabel,
                    style: TextStyle(
                      color: isRamadanMode
                          ? RamadanColors.textSecondary
                          : AppColors.onSurfaceSubtle,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        '🔥',
                        style: TextStyle(fontSize: 13),
                      ),
                      const SizedBox(width: 3),
                      Text(
                        '$streakDays $daysLabel',
                        style: TextStyle(
                          color: isRamadanMode
                              ? RamadanColors.textPrimary
                              : AppColors.onSurfaceStrong,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  if (isRamadanMode) ...[
                    const SizedBox(height: 2),
                    Text(
                      mashaAllahLabel,
                      style: const TextStyle(
                        color: RamadanColors.success,
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Custom painter for the circular progress ring supporting completed (green) and Qadha (blue) segments.
class _CircularProgressPainter extends CustomPainter {
  final double completedProgress;
  final double qadhaProgress;
  final Color progressColor;
  final Color qadhaColor;
  final Color backgroundColor;
  final double strokeWidth;

  _CircularProgressPainter({
    required this.completedProgress,
    required this.qadhaProgress,
    required this.progressColor,
    this.qadhaColor = const Color(0xFF2563EB),
    required this.backgroundColor,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    // 1. Background track
    final bgPaint = Paint()
      ..color = backgroundColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, bgPaint);

    double startAngle = -math.pi / 2;

    // 2. Completed arc (Green)
    if (completedProgress > 0) {
      final completedPaint = Paint()
        ..color = progressColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;

      final sweepAngle = 2 * math.pi * completedProgress;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        false,
        completedPaint,
      );
      startAngle += sweepAngle;
    }

    // 3. Qadha arc (Blue)
    if (qadhaProgress > 0) {
      final qadhaPaint = Paint()
        ..color = qadhaColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;

      final sweepAngle = 2 * math.pi * qadhaProgress;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        false,
        qadhaPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _CircularProgressPainter oldDelegate) {
    return oldDelegate.completedProgress != completedProgress ||
        oldDelegate.qadhaProgress != qadhaProgress ||
        oldDelegate.progressColor != progressColor ||
        oldDelegate.qadhaColor != qadhaColor;
  }
}