import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';

enum SocialButtonVariant { outlineDark, filledLight }

class SocialLoginButton extends StatelessWidget {
  final String title;
  final VoidCallback? onPressed;
  final Widget? icon;
  final bool isLoading;
  final SocialButtonVariant variant;

  const SocialLoginButton({
    super.key,
    required this.title,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.variant = SocialButtonVariant.outlineDark,
  });

  factory SocialLoginButton.google({
    Key? key,
    required String title,
    required VoidCallback? onPressed,
    bool isLoading = false,
    SocialButtonVariant variant = SocialButtonVariant.outlineDark,
  }) {
    return SocialLoginButton(
      key: key,
      title: title,
      onPressed: onPressed,
      isLoading: isLoading,
      variant: variant,
      icon: const GoogleLogoIcon(size: 20),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isFilled = variant == SocialButtonVariant.filledLight;

    final Color bgColor = isFilled ? Colors.white : const Color(0x33011C13);
    final Color textColor = isFilled ? const Color(0xFF1F1F1F) : AppColors.textPrimary;
    final BorderSide borderSide = isFilled
        ? BorderSide.none
        : const BorderSide(color: Color(0x33109B67), width: 1.2);

    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton(
        onPressed: isLoading ? null : onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: bgColor,
          side: borderSide,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          elevation: isFilled ? 1 : 0,
        ),
        child: isLoading
            ? SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.2,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    isFilled ? AppColors.primaryDark : AppColors.accentGold,
                  ),
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null) ...[
                    icon!,
                    const SizedBox(width: 12),
                  ],
                  Text(
                    title,
                    style: TextStyle(
                      color: textColor,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.2,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

/// Custom Google "G" emblem drawn natively with canvas
class GoogleLogoIcon extends StatelessWidget {
  final double size;

  const GoogleLogoIcon({super.key, this.size = 20});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size),
      painter: _GoogleLogoPainter(),
    );
  }
}

class _GoogleLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double radius = size.width / 2;
    final Offset center = Offset(radius, radius);
    final Rect rect = Rect.fromCircle(center: center, radius: radius);

    final Paint bluePaint = Paint()
      ..color = const Color(0xFF4285F4)
      ..style = PaintingStyle.fill;
    final Paint greenPaint = Paint()
      ..color = const Color(0xFF34A853)
      ..style = PaintingStyle.fill;
    final Paint yellowPaint = Paint()
      ..color = const Color(0xFFFBBC05)
      ..style = PaintingStyle.fill;
    final Paint redPaint = Paint()
      ..color = const Color(0xFFEA4335)
      ..style = PaintingStyle.fill;

    // Draw Blue Bar
    final Path bluePath = Path()
      ..moveTo(center.dx, center.dy - radius * 0.2)
      ..lineTo(size.width, center.dy - radius * 0.2)
      ..lineTo(size.width, center.dy + radius * 0.2)
      ..lineTo(center.dx, center.dy + radius * 0.2)
      ..close();

    // Draw Arcs
    canvas.drawArc(rect, -0.785, 1.57, true, bluePaint);
    canvas.drawArc(rect, 0.785, 1.57, true, greenPaint);
    canvas.drawArc(rect, 2.355, 1.57, true, yellowPaint);
    canvas.drawArc(rect, 3.925, 1.57, true, redPaint);

    canvas.drawPath(bluePath, bluePaint);

    // Inner cutout
    final Paint innerCutout = Paint()
      ..color = Colors.transparent
      ..blendMode = BlendMode.clear;

    canvas.drawCircle(center, radius * 0.55, innerCutout);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
