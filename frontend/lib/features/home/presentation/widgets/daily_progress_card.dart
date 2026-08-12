import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Daily progress card with circular progress indicator,
/// completed/total count, and streak counter.
/// Supports [isRamadanMode] for Ramadan-specific subtext and "MashaAllah!" label.
class DailyProgressCard extends StatelessWidget {
  final int completedTasks;
  final int totalTasks;
  final int streakDays;
  final bool isRamadanMode;

  const DailyProgressCard({
    super.key,
    required this.completedTasks,
    required this.totalTasks,
    required this.streakDays,
    this.isRamadanMode = false,
  });

  double get _progressPercent =>
      totalTasks > 0 ? (completedTasks / totalTasks) : 0.0;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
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
                const Text(
                  'Daily Progress',
                  style: TextStyle(
                    color: Color(0xFF112016),
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isRamadanMode
                      ? "Let's make every moment\ncount this Ramadan."
                      : 'Keep going',
                  style: TextStyle(
                    color: Colors.blueGrey.shade700,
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
                progress: _progressPercent,
                progressColor: const Color(0xFF297933),
                backgroundColor: const Color(0xFFE8F5E9),
                strokeWidth: 5.5,
              ),
              child: Center(
                child: Text(
                  '${(_progressPercent * 100).round()}%',
                  style: const TextStyle(
                    color: Color(0xFF112016),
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
                  const Text(
                    'Complete',
                    style: TextStyle(
                      color: Color(0xFF475569),
                      fontSize: 10.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 3),
                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: '$completedTasks',
                          style: const TextStyle(
                            color: Color(0xFF297933),
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        TextSpan(
                          text: ' / $totalTasks',
                          style: const TextStyle(
                            color: Color(0xFF334155),
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              // Divider
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Container(
                  width: 1,
                  height: 32,
                  color: Colors.grey.shade200,
                ),
              ),

              // Streak Block
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Streak',
                    style: TextStyle(
                      color: Color(0xFF475569),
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
                        '$streakDays Days',
                        style: const TextStyle(
                          color: Color(0xFF112016),
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  if (isRamadanMode) ...[
                    const SizedBox(height: 2),
                    const Text(
                      'MashaAllah!',
                      style: TextStyle(
                        color: Color(0xFF2E7D32),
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

/// Custom painter for the circular progress ring.
class _CircularProgressPainter extends CustomPainter {
  final double progress;
  final Color progressColor;
  final Color backgroundColor;
  final double strokeWidth;

  _CircularProgressPainter({
    required this.progress,
    required this.progressColor,
    required this.backgroundColor,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    // Background track
    final bgPaint = Paint()
      ..color = backgroundColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, bgPaint);

    // Progress arc
    final progressPaint = Paint()
      ..color = progressColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final sweepAngle = 2 * math.pi * progress;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      sweepAngle,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _CircularProgressPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}