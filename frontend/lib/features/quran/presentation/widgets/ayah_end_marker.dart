import 'dart:math' as math;
import 'package:flutter/material.dart';

/// The circled ayah-number ornament, drawn with [CustomPainter],
/// supporting Arabic-Indic digits when requested or localized.
class AyahEndMarker extends StatelessWidget {
  final int ayahNumber;
  final double size;
  final Color? borderColor;
  final Color? fillColor;
  final Color? textColor;
  final bool useArabicIndic;

  const AyahEndMarker({
    super.key,
    required this.ayahNumber,
    this.size = 28.0,
    this.borderColor,
    this.fillColor,
    this.textColor,
    this.useArabicIndic = false,
  });

  static String toArabicIndic(int number) {
    const arabicDigits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    final s = number.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      final codeUnit = s.codeUnitAt(i);
      if (codeUnit >= 48 && codeUnit <= 57) {
        buffer.write(arabicDigits[codeUnit - 48]);
      } else {
        buffer.write(s[i]);
      }
    }
    return buffer.toString();
  }

  @override
  Widget build(BuildContext context) {
    final effectiveBorderColor = borderColor ?? const Color(0xFF6B7256);
    final effectiveFillColor = fillColor ?? Colors.transparent;
    final effectiveTextColor = textColor ?? const Color(0xFF2E3A2F);
    final displayText = useArabicIndic ? toArabicIndic(ayahNumber) : '$ayahNumber';

    return CustomPaint(
      size: Size(size, size),
      painter: _AyahOrnamentPainter(
        borderColor: effectiveBorderColor,
        fillColor: effectiveFillColor,
      ),
      child: SizedBox(
        width: size,
        height: size,
        child: Center(
          child: Text(
            displayText,
            style: TextStyle(
              fontSize: size * 0.42,
              fontWeight: FontWeight.w700,
              color: effectiveTextColor,
              height: 1.0,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}

class _AyahOrnamentPainter extends CustomPainter {
  final Color borderColor;
  final Color fillColor;

  _AyahOrnamentPainter({
    required this.borderColor,
    required this.fillColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    final fillPaint = Paint()
      ..color = fillColor
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius - 1, fillPaint);

    final borderPaint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3;

    // Outer decorative polygon / rosette
    const int petals = 8;
    final path = Path();
    for (int i = 0; i < petals * 2; i++) {
      final r = (i % 2 == 0) ? radius - 1.2 : radius - 3.2;
      final angle = (i * math.pi) / petals;
      final x = center.dx + r * math.cos(angle);
      final y = center.dy + r * math.sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    canvas.drawPath(path, borderPaint);

    // Inner thin circular ring
    final innerPaint = Paint()
      ..color = borderColor.withValues(alpha: 0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;
    canvas.drawCircle(center, radius - 4.2, innerPaint);
  }

  @override
  bool shouldRepaint(covariant _AyahOrnamentPainter oldDelegate) {
    return oldDelegate.borderColor != borderColor ||
        oldDelegate.fillColor != fillColor;
  }
}
