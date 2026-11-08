import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';

class ZikrOverviewCard extends StatelessWidget {
  final int todayTotal;
  final double dailyGoalPercentage;
  final int streakDays;
  final int allTimeTotal;
  final int dailyGoal;
  final VoidCallback? onStartDhikrTap;

  const ZikrOverviewCard({
    super.key,
    required this.todayTotal,
    required this.dailyGoalPercentage,
    required this.streakDays,
    required this.allTimeTotal,
    this.dailyGoal = 0,
    this.onStartDhikrTap,
  });

  String _formatNumber(int number) {
    if (number < 1000) return number.toString();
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

  @override
  Widget build(BuildContext context) {
    final hasDailyGoal = dailyGoal > 0;
    final progress = hasDailyGoal
        ? (todayTotal / dailyGoal).clamp(0.0, 1.0)
        : (todayTotal > 0 ? 1.0 : 0.0);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: AppColors.surfaceBorder,
          width: 1.2,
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
          // ── Hero Summary Section (Today's Total + Ring / Bar) ──
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Circular Progress Ring for Today
              SizedBox(
                width: 76,
                height: 76,
                child: CustomPaint(
                  painter: _GoalRingPainter(
                    progress: progress,
                    trackColor: const Color(0xFFE8F5E9),
                    progressColor: AppColors.emeraldDeep,
                    strokeWidth: 7.5,
                  ),
                  child: Center(
                    child: Icon(
                      todayTotal > 0
                          ? Icons.check_circle_rounded
                          : Icons.eco_rounded,
                      color: AppColors.emeraldDeep,
                      size: 28,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          _formatNumber(todayTotal),
                          style: const TextStyle(
                            color: AppColors.onSurfaceStrong,
                            fontSize: 32,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                            height: 1.1,
                          ),
                        ),
                        if (hasDailyGoal) ...[
                          const SizedBox(width: 6),
                          Text(
                            '/ ${_formatNumber(dailyGoal)}',
                            style: const TextStyle(
                              color: AppColors.onSurfaceMuted,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Total Dhikr Today',
                      style: TextStyle(
                        color: AppColors.emeraldDeep,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.1,
                      ),
                    ),
                    if (hasDailyGoal) ...[
                      const SizedBox(height: 2),
                      Text(
                        '${dailyGoalPercentage.toInt()}% of daily target reached',
                        style: const TextStyle(
                          color: AppColors.onSurfaceMuted,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ] else if (todayTotal == 0) ...[
                      const SizedBox(height: 4),
                      GestureDetector(
                        onTap: onStartDhikrTap,
                        child: const Text(
                          'No dhikr yet today. Tap to start 🌿',
                          style: TextStyle(
                            color: AppColors.emeraldDeep,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),
          const Divider(height: 1, color: AppColors.surfaceDivider),
          const SizedBox(height: 16),

          // ── Secondary Stats Row: All-Time Total, Streak, Goal ──
          Row(
            children: [
              _SecondaryStat(
                icon: Icons.workspace_premium_rounded,
                iconColor: AppColors.emeraldDeep,
                value: _formatNumber(allTimeTotal),
                label: 'All-Time Total',
              ),
              Container(
                height: 36,
                width: 1,
                color: AppColors.surfaceDivider,
              ),
              _SecondaryStat(
                icon: Icons.local_fire_department_rounded,
                iconColor: AppColors.streakFlame,
                value: '$streakDays ${streakDays == 1 ? 'Day' : 'Days'}',
                label: 'Daily Streak',
              ),
              Container(
                height: 36,
                width: 1,
                color: AppColors.surfaceDivider,
              ),
              _SecondaryStat(
                icon: Icons.track_changes_rounded,
                iconColor: AppColors.primaryMedium,
                value: hasDailyGoal ? '${dailyGoalPercentage.toInt()}%' : 'None',
                label: 'Daily Target',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SecondaryStat extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;

  const _SecondaryStat({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 16, color: iconColor),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  value,
                  style: const TextStyle(
                    color: AppColors.onSurfaceStrong,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.onSurfaceMuted,
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _GoalRingPainter extends CustomPainter {
  final double progress;
  final Color trackColor;
  final Color progressColor;
  final double strokeWidth;

  const _GoalRingPainter({
    required this.progress,
    required this.trackColor,
    required this.progressColor,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    canvas.drawCircle(center, radius, trackPaint);

    if (progress > 0) {
      final progressPaint = Paint()
        ..color = progressColor
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = strokeWidth;

      const startAngle = -math.pi / 2;
      final sweepAngle = 2 * math.pi * progress.clamp(0.0, 1.0);
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        false,
        progressPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _GoalRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.progressColor != progressColor ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
