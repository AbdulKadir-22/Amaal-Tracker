import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../constants/assets/icon_assets.dart';
import '../../utils/qibla_calculator.dart';

/// Custom-painted interactive Qibla Compass widget matching the design.
///
/// Features a vector dial with degree ticks, N/E/S/W labels,
/// a Kaaba icon marker at [qiblaBearing], an animated green needle,
/// and a degree pill badge below the dial.
class QiblaCompass extends StatelessWidget {
  final double qiblaBearing;
  final double deviceHeading;
  final double compassRadius;

  static const double defaultSize = 300.0;
  static const Duration animDuration = Duration(milliseconds: 200);

  const QiblaCompass({
    super.key,
    required this.qiblaBearing,
    required this.deviceHeading,
    this.compassRadius = 140.0,
  });

  @override
  Widget build(BuildContext context) {
    // Relative angle for the needle pointing to Qibla
    final relativeNeedleAngle = (qiblaBearing - deviceHeading) * (math.pi / 180.0);
    // Relative angle for dial rotation based on device compass heading
    final dialRotationAngle = -deviceHeading * (math.pi / 180.0);

    final directionText = QiblaCalculator.getDirectionLabel(qiblaBearing);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: defaultSize,
          height: defaultSize,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // ── 1. Animated Rotating Compass Dial ──
              TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: dialRotationAngle),
                duration: animDuration,
                curve: Curves.easeOutCubic,
                builder: (context, angle, child) {
                  return Transform.rotate(
                    angle: angle,
                    child: child,
                  );
                },
                child: CustomPaint(
                  size: const Size(defaultSize, defaultSize),
                  painter: _CompassDialPainter(
                    qiblaBearing: qiblaBearing,
                  ),
                ),
              ),

              // ── 2. Kaaba Marker on Dial Rim (Rotates with Dial) ──
              TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: dialRotationAngle),
                duration: animDuration,
                curve: Curves.easeOutCubic,
                builder: (context, angle, child) {
                  final totalKaabaRad = angle + (qiblaBearing - 90) * (math.pi / 180.0);
                  final r = compassRadius - 16.0;
                  final kaabaX = r * math.cos(totalKaabaRad);
                  final kaabaY = r * math.sin(totalKaabaRad);

                  return Transform.translate(
                    offset: Offset(kaabaX, kaabaY),
                    child: Container(
                      width: 36,
                      height: 36,
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: AppColors.primaryDark,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.accentGold,
                          width: 2.0,
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x44000000),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                      child: Image.asset(
                        IconAssets.appIconForeground,
                        errorBuilder: (context, error, stackTrace) => const Icon(
                          Icons.mosque_rounded,
                          color: AppColors.accentGold,
                          size: 20,
                        ),
                      ),
                    ),
                  );
                },
              ),

              // ── 3. Smooth Animated Green Needle Pointer ──
              TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: relativeNeedleAngle),
                duration: animDuration,
                curve: Curves.easeOutCubic,
                builder: (context, angle, child) {
                  return Transform.rotate(
                    angle: angle,
                    child: child,
                  );
                },
                child: const _NeedlePointerWidget(),
              ),
            ],
          ),
        ),

        const SizedBox(height: AppSpacing.md),

        // ── 4. Degree + Direction Label Pill Badge ──
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: AppColors.primaryMedium.withAlpha(50),
              width: 1.0,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x1A000000),
                blurRadius: 12,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${qiblaBearing.round()}°',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryDark,
                  height: 1.1,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                directionText,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// CustomPainter for rendering crisp vector compass dial with degree ticks & cardinal letters.
/// CustomPainter for rendering crisp vector compass dial with a raised 
/// outer bezel, degree ticks, and cardinal letters.
class _CompassDialPainter extends CustomPainter {
  final double qiblaBearing;

  _CompassDialPainter({required this.qiblaBearing});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    
    // The absolute outer radius of the compass dial
    final outerRadius = math.min(size.width, size.height) / 2 - 8;
    // The width of the thick outer ring (bezel)
    const bezelWidth = 46.0;
    // The radius for the inner circle where the needle spins
    final innerRadius = outerRadius - bezelWidth;

    // ── 1. Outer Bezel Drop Shadow ──
    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.06)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12.0);
    canvas.drawCircle(center, outerRadius, shadowPaint);

    // ── 2. Outer Bezel Background (White Ring) ──
    final bezelPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, outerRadius, bezelPaint);

    // ── 3. Inner Face Background (Off-white) ──
    final innerBgPaint = Paint()
      ..color = const Color(0xFFFBFBF9)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, innerRadius, innerBgPaint);

    // ── 4. Inner Boundary Line ──
    // Subtle line separating the white bezel from the inner face
    final innerBorderPaint = Paint()
      ..color = const Color(0xFFEBEBEB)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    canvas.drawCircle(center, innerRadius, innerBorderPaint);

    // ── 5. Outer Boundary Line ──
    final outerBorderPaint = Paint()
      ..color = const Color(0xFFF0F0F0)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    canvas.drawCircle(center, outerRadius, outerBorderPaint);

    // ── 6. Ticks & Degree Markings ──
    final tickPaint = Paint()
      ..color = const Color(0xFFB0BEC5)
      ..strokeWidth = 1.0;

    final majorTickPaint = Paint()
      ..color = const Color(0xFF07452E)
      ..strokeWidth = 1.5;

    for (int deg = 0; deg < 360; deg += 5) {
      final isMajor = deg % 30 == 0;
      final tickLength = isMajor ? 8.0 : 4.0;
      final currentPaint = isMajor ? majorTickPaint : tickPaint;

      final rad = (deg - 90) * (math.pi / 180.0);
      
      // Draw ticks slightly inset from the absolute outer edge
      final tickOuterR = outerRadius - 4;
      final tickInnerR = tickOuterR - tickLength;
      
      final outerX = center.dx + tickOuterR * math.cos(rad);
      final outerY = center.dy + tickOuterR * math.sin(rad);
      final innerX = center.dx + tickInnerR * math.cos(rad);
      final innerY = center.dy + tickInnerR * math.sin(rad);

      canvas.drawLine(
        Offset(outerX, outerY),
        Offset(innerX, innerY),
        currentPaint,
      );

      // Degree Text & Cardinal Labels for major ticks
      if (isMajor) {
        String labelText = '$deg';
        bool isCardinal = false;
        
        if (deg == 0) {
          labelText = 'N';
          isCardinal = true;
        } else if (deg == 90) {
          labelText = 'E';
          isCardinal = true;
        } else if (deg == 180) {
          labelText = 'S';
          isCardinal = true;
        } else if (deg == 270) {
          labelText = 'W';
          isCardinal = true;
        }

        final textStyle = TextStyle(
          color: isCardinal ? const Color(0xFF07452E) : const Color(0xFF4A5C54),
          fontSize: isCardinal ? 18 : 11,
          fontWeight: isCardinal ? FontWeight.w800 : FontWeight.w600,
        );

        final textPainter = TextPainter(
          text: TextSpan(text: labelText, style: textStyle),
          textDirection: TextDirection.ltr,
        )..layout();

        // Position the text perfectly centered within the remaining bezel space
        final textRad = (deg - 90) * (math.pi / 180.0);
        final textDist = outerRadius - (bezelWidth / 2) - 2; 
        
        final tx = center.dx + textDist * math.cos(textRad) - textPainter.width / 2;
        final ty = center.dy + textDist * math.sin(textRad) - textPainter.height / 2;

        textPainter.paint(canvas, Offset(tx, ty));
      }
    }
  }

  @override
  bool shouldRepaint(covariant _CompassDialPainter oldDelegate) {
    return oldDelegate.qiblaBearing != qiblaBearing;
  }
}

/// Vector needle pointer with green dual-tone diamond & gold center pin.
/// Vector needle pointer matching the provided design:
/// A large dual-tone green diamond with a drop shadow and a 3D gold center pin.
class _NeedlePointerWidget extends StatelessWidget {
  const _NeedlePointerWidget();

  @override
  Widget build(BuildContext context) {
    // Increased size to allow the needle to stretch appropriately across the dial
    return SizedBox(
      width: 200,
      height: 200,
      child: CustomPaint(
        painter: _NeedlePainter(),
      ),
    );
  }
}

class _NeedlePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    
    // Dimensions for the elongated diamond needle
    final topNeedleLength = size.height / 2 - 10;
    final bottomNeedleLength = size.height / 2 - 5; // Slightly longer bottom for balance
    const needleWidth = 32.0;

    // ── 1. Drop Shadow ──
    final shadowPath = Path()
      ..moveTo(center.dx, center.dy - topNeedleLength)
      ..lineTo(center.dx + needleWidth / 2, center.dy)
      ..lineTo(center.dx, center.dy + bottomNeedleLength)
      ..lineTo(center.dx - needleWidth / 2, center.dy)
      ..close();

    // Draw offset shadow with blur
    canvas.save();
    canvas.translate(6, 6); // Offset the shadow to the bottom-right
    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.15)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8.0);
    canvas.drawPath(shadowPath, shadowPaint);
    canvas.restore();

    // ── 2. Left Half (Lighter Green) ──
    final leftPath = Path()
      ..moveTo(center.dx, center.dy - topNeedleLength)
      ..lineTo(center.dx, center.dy + bottomNeedleLength)
      ..lineTo(center.dx - needleWidth / 2, center.dy)
      ..close();

    final leftPaint = Paint()
      ..color = const Color(0xFF386339) // Matched lighter green from image
      ..style = PaintingStyle.fill;
    canvas.drawPath(leftPath, leftPaint);

    // ── 3. Right Half (Darker Green) ──
    final rightPath = Path()
      ..moveTo(center.dx, center.dy - topNeedleLength)
      ..lineTo(center.dx, center.dy + bottomNeedleLength)
      ..lineTo(center.dx + needleWidth / 2, center.dy)
      ..close();

    final rightPaint = Paint()
      ..color = const Color(0xFF1D4222) // Matched darker green from image
      ..style = PaintingStyle.fill;
    canvas.drawPath(rightPath, rightPaint);

    // ── 4. Center Gold Pin with Highlight ──
    // Base gold circle
    final pinOuterPaint = Paint()
      ..color = const Color(0xFFD6AB51)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, 10.0, pinOuterPaint);

    // Inner highlight for a 3D spherical effect
    final pinInnerPaint = Paint()
      ..color = const Color(0xFFF3D991)
      ..style = PaintingStyle.fill;
    // Offset the highlight slightly to the top-left to match the lighting angle
    canvas.drawCircle(Offset(center.dx - 2, center.dy - 2), 5.0, pinInnerPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}