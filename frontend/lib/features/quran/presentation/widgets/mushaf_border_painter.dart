import 'package:flutter/material.dart';

class MushafBorderPainter extends CustomPainter {
  final Color borderColor;
  final Color accentColor;

  const MushafBorderPainter({
    this.borderColor = const Color(0xFF6F7B55),
    this.accentColor = const Color(0xFFC7B376),
  });

  @override
  void paint(Canvas canvas, Size size) {
    final outerPaint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    final innerPaint = Paint()
      ..color = borderColor.withValues(alpha: 0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    final goldPaint = Paint()
      ..color = accentColor.withValues(alpha: 0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;

    // Outer rect
    final outerRRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(2, 2, size.width - 4, size.height - 4),
      const Radius.circular(8),
    );
    canvas.drawRRect(outerRRect, outerPaint);

    // Inner rect
    final innerRRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(7, 7, size.width - 14, size.height - 14),
      const Radius.circular(5),
    );
    canvas.drawRRect(innerRRect, innerPaint);

    // Thin accent rect
    final accentRRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(10, 10, size.width - 20, size.height - 20),
      const Radius.circular(4),
    );
    canvas.drawRRect(accentRRect, goldPaint);

    // Decorative corner rosettes
    _drawCornerOrnament(canvas, const Offset(6, 6), borderColor);
    _drawCornerOrnament(canvas, Offset(size.width - 6, 6), borderColor);
    _drawCornerOrnament(canvas, Offset(6, size.height - 6), borderColor);
    _drawCornerOrnament(canvas, Offset(size.width - 6, size.height - 6), borderColor);
  }

  void _drawCornerOrnament(Canvas canvas, Offset center, Color color) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, 2.5, paint);
  }

  @override
  bool shouldRepaint(covariant MushafBorderPainter oldDelegate) {
    return oldDelegate.borderColor != borderColor ||
        oldDelegate.accentColor != accentColor;
  }
}
