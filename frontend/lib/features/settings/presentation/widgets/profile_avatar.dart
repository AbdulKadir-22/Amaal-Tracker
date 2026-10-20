import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../constants/enums/gender.dart';

class ProfileAvatar extends StatelessWidget {
  final double radius;
  final Gender? gender;
  final VoidCallback? onEditTap;
  final bool showEditBadge;

  const ProfileAvatar({
    super.key,
    this.radius = 54,
    this.gender,
    this.onEditTap,
    this.showEditBadge = false,
  });

  @override
  Widget build(BuildContext context) {
    final bool isFemale = gender == Gender.female;

    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        // Outer glow/border ring
        Container(
          width: radius * 2,
          height: radius * 2,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isFemale ? const Color(0xFFF6E7D2) : const Color(0xFFE2ECE7),
            border: Border.all(
              color: Colors.white,
              width: 3.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.12),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: ClipOval(
            child: CustomPaint(
              painter: isFemale
                  ? _MuslimahAvatarPainter()
                  : _MuslimManAvatarPainter(),
            ),
          ),
        ),

        // Optional Edit Floating Badge
        if (showEditBadge && onEditTap != null)
          Positioned(
            bottom: 0,
            right: 0,
            child: GestureDetector(
              onTap: onEditTap,
              child: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFE8F5E9),
                  border: Border.all(
                    color: Colors.white,
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.12),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.edit_outlined,
                  size: 16,
                  color: AppColors.emeraldDeep,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Custom painter rendering a clean, stylized Muslimah profile illustration (hijab + flower clip)
class _MuslimahAvatarPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Face / skin
    final skinPaint = Paint()..color = const Color(0xFFF9DCB9);
    final faceRect = Rect.fromCenter(
      center: Offset(w * 0.58, h * 0.50),
      width: w * 0.44,
      height: h * 0.52,
    );
    canvas.drawOval(faceRect, skinPaint);

    // Hijab (forest / sage green drape)
    final hijabPaint = Paint()
      ..color = const Color(0xFF3B5D45)
      ..style = PaintingStyle.fill;

    final hijabPath = Path();
    hijabPath.moveTo(0, h);
    hijabPath.lineTo(w * 0.15, h * 0.52);
    hijabPath.cubicTo(
      w * 0.15,
      h * 0.20,
      w * 0.40,
      h * 0.12,
      w * 0.62,
      h * 0.18,
    );
    hijabPath.cubicTo(
      w * 0.72,
      h * 0.22,
      w * 0.72,
      h * 0.35,
      w * 0.65,
      h * 0.48,
    );
    hijabPath.quadraticBezierTo(w * 0.52, h * 0.60, w * 0.58, h * 0.76);
    hijabPath.quadraticBezierTo(w * 0.62, h * 0.90, w * 0.75, h);
    hijabPath.lineTo(0, h);
    hijabPath.close();

    canvas.drawPath(hijabPath, hijabPaint);

    // Hijab Fold / Highlight
    final foldPaint = Paint()
      ..color = const Color(0xFF4B6F55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    final foldPath = Path();
    foldPath.moveTo(w * 0.35, h * 0.30);
    foldPath.quadraticBezierTo(w * 0.45, h * 0.25, w * 0.55, h * 0.32);
    canvas.drawPath(foldPath, foldPaint);

    // Floral Hijab Pin / Accessory
    final pinPaint = Paint()
      ..color = const Color(0xFFE8ECE9)
      ..style = PaintingStyle.fill;

    final pinCenter = Offset(w * 0.52, h * 0.34);
    for (int i = 0; i < 5; i++) {
      final angle = (i * 72) * 3.14159 / 180;
      final petalOffset = Offset(
        pinCenter.dx + 4.5 * (angle > 1.5 ? -0.8 : 0.8),
        pinCenter.dy + 4.5 * (angle > 3.0 ? -0.8 : 0.8),
      );
      canvas.drawCircle(petalOffset, 2.2, pinPaint);
    }
    canvas.drawCircle(
      pinCenter,
      2.0,
      Paint()..color = const Color(0xFFE5C158),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Custom painter rendering a clean, stylized Muslim brother profile illustration (kufi / thobe)
class _MuslimManAvatarPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Thobe / Robe shoulders
    final thobePaint = Paint()..color = const Color(0xFF1E4C38);
    final thobePath = Path();
    thobePath.moveTo(w * 0.10, h);
    thobePath.quadraticBezierTo(w * 0.15, h * 0.70, w * 0.35, h * 0.68);
    thobePath.lineTo(w * 0.50, h * 0.76);
    thobePath.lineTo(w * 0.65, h * 0.68);
    thobePath.quadraticBezierTo(w * 0.85, h * 0.70, w * 0.90, h);
    thobePath.close();
    canvas.drawPath(thobePath, thobePaint);

    // Collar / Inner garment
    final innerPaint = Paint()..color = Colors.white;
    final innerPath = Path();
    innerPath.moveTo(w * 0.40, h * 0.66);
    innerPath.lineTo(w * 0.50, h * 0.77);
    innerPath.lineTo(w * 0.60, h * 0.66);
    innerPath.close();
    canvas.drawPath(innerPath, innerPaint);

    // Neck
    final neckPaint = Paint()..color = const Color(0xFFE8C6A5);
    final neckRect = Rect.fromCenter(
      center: Offset(w * 0.50, h * 0.60),
      width: w * 0.22,
      height: h * 0.20,
    );
    canvas.drawRect(neckRect, neckPaint);

    // Head / Face
    final facePaint = Paint()..color = const Color(0xFFF3D2B3);
    final faceRect = Rect.fromCenter(
      center: Offset(w * 0.50, h * 0.45),
      width: w * 0.40,
      height: h * 0.44,
    );
    canvas.drawOval(faceRect, facePaint);

    // Beard
    final beardPaint = Paint()..color = const Color(0xFF2C2523);
    final beardPath = Path();
    beardPath.moveTo(w * 0.32, h * 0.46);
    beardPath.quadraticBezierTo(w * 0.34, h * 0.68, w * 0.50, h * 0.69);
    beardPath.quadraticBezierTo(w * 0.66, h * 0.68, w * 0.68, h * 0.46);
    beardPath.quadraticBezierTo(w * 0.62, h * 0.58, w * 0.50, h * 0.60);
    beardPath.quadraticBezierTo(w * 0.38, h * 0.58, w * 0.32, h * 0.46);
    beardPath.close();
    canvas.drawPath(beardPath, beardPaint);

    // Kufi / Prayer Cap
    final capPaint = Paint()..color = const Color(0xFFFFFFFF);
    final capPath = Path();
    capPath.moveTo(w * 0.28, h * 0.38);
    capPath.cubicTo(w * 0.28, h * 0.16, w * 0.72, h * 0.16, w * 0.72, h * 0.38);
    capPath.close();
    canvas.drawPath(capPath, capPaint);

    // Cap embroidery line
    final trimPaint = Paint()
      ..color = const Color(0xFFE5C158)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    canvas.drawLine(
      Offset(w * 0.29, h * 0.37),
      Offset(w * 0.71, h * 0.37),
      trimPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
