import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../../app/theme/app_colors.dart';

/// Reusable pointy-top hexagon badge widget.
///
/// If [isEarned] is true:
/// - Drawn with a rich emerald green background and beveled gold border.
/// - Shows the provided [icon] in bright white / gold.
///
/// If [isEarned] is false (locked):
/// - Drawn with a muted taupe-gray background and subtle border.
/// - Shows the provided [icon] dimmed with a padlock overlay.
class HexagonBadgeWidget extends StatelessWidget {
  final IconData icon;
  final bool isEarned;
  final double size;
  final double? iconSize;

  const HexagonBadgeWidget({
    super.key,
    required this.icon,
    this.isEarned = false,
    this.size = 58,
    this.iconSize,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveIconSize = iconSize ?? (size * 0.42);

    return RepaintBoundary(
      child: CustomPaint(
        size: Size(size, size),
        painter: _HexagonPainter(isEarned: isEarned),
        child: SizedBox(
          width: size,
          height: size,
          child: Center(
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(
                  icon,
                  size: effectiveIconSize,
                  color: isEarned
                      ? AppColors.goldLight
                      : const Color(0xFF9E9E9E),
                ),
                if (!isEarned)
                  Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.45),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.lock_rounded,
                      size: effectiveIconSize * 0.65,
                      color: Colors.white.withValues(alpha: 0.9),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HexagonPainter extends CustomPainter {
  final bool isEarned;

  const _HexagonPainter({required this.isEarned});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    final outerPath = _createPointyHexagonPath(center, radius);

    if (isEarned) {
      // 1. Outer gold border
      final goldPaint = Paint()
        ..shader = const LinearGradient(
          colors: [
            AppColors.goldLight,
            AppColors.accentGold,
            AppColors.goldDark,
            AppColors.goldLight,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
        ..style = PaintingStyle.fill;

      canvas.drawPath(outerPath, goldPaint);

      // 2. Inner green fill
      final innerRadius = radius - 2.8;
      final innerPath = _createPointyHexagonPath(center, innerRadius);

      final greenPaint = Paint()
        ..shader = const LinearGradient(
          colors: [
            Color(0xFF0F4E34),
            Color(0xFF083322),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
        ..style = PaintingStyle.fill;

      canvas.drawPath(innerPath, greenPaint);

      // 3. Inner subtle gold line
      final accentRadius = innerRadius - 2.2;
      final accentPath = _createPointyHexagonPath(center, accentRadius);
      final accentPaint = Paint()
        ..color = AppColors.accentGold.withValues(alpha: 0.4)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8;

      canvas.drawPath(accentPath, accentPaint);
    } else {
      // Locked: Muted taupe-gray
      final borderPaint = Paint()
        ..color = const Color(0xFFD4CEC3)
        ..style = PaintingStyle.fill;

      canvas.drawPath(outerPath, borderPaint);

      final innerRadius = radius - 2.5;
      final innerPath = _createPointyHexagonPath(center, innerRadius);

      final fillPaint = Paint()
        ..color = const Color(0xFFE8E4DC)
        ..style = PaintingStyle.fill;

      canvas.drawPath(innerPath, fillPaint);
    }
  }

  Path _createPointyHexagonPath(Offset center, double radius) {
    final path = Path();
    for (int i = 0; i < 6; i++) {
      final angle = -math.pi / 2 + i * (2 * math.pi / 6);
      final x = center.dx + radius * math.cos(angle);
      final y = center.dy + radius * math.sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    return path;
  }

  @override
  bool shouldRepaint(covariant _HexagonPainter oldDelegate) {
    return oldDelegate.isEarned != isEarned;
  }
}
