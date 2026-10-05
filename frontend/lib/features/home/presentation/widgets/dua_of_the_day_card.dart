import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../dua/domain/entities/dua_entity.dart';

/// Card displaying the Dua of the Day with Arabic text,
/// English translation, decorative lantern icon, and share button.
class DuaOfTheDayCard extends StatelessWidget {
  final DuaEntity? dua;
  final bool isLoading;

  const DuaOfTheDayCard({
    super.key,
    required this.dua,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: _cardDecoration(),
        child: const Center(
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColors.accentGold,
            ),
          ),
        ),
      );
    }

    if (dua == null) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Decorative lantern icon ──
          _LanternDecoration(),
          const SizedBox(width: 12),

          // ── Dua content ──
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header row with title and share icon
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Dua of the Day',
                      style: TextStyle(
                        color: AppColors.accentGold,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        // TODO: Phase 3 — share functionality
                      },
                      child: Icon(
                        Icons.share_outlined,
                        color: AppColors.textMuted.withValues(alpha: 0.6),
                        size: 18,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Arabic text
                Text(
                  dua!.arabic,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    height: 1.6,
                  ),
                  textDirection: TextDirection.rtl,
                ),
                const SizedBox(height: 10),

                // English translation
                Text(
                  '"${dua!.translation}"',
                  style: TextStyle(
                    color: AppColors.textPrimary.withValues(alpha: 0.75),
                    fontSize: 12.5,
                    fontStyle: FontStyle.italic,
                    height: 1.5,
                  ),
                ),

                // Reference
                if (dua!.reference != null && dua!.reference!.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    '— ${dua!.reference}',
                    style: TextStyle(
                      color: AppColors.accentGold.withValues(alpha: 0.7),
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      gradient: const LinearGradient(
        colors: [
          Color(0xFF0A3D2A),
          Color(0xFF0B4A33),
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(
        color: AppColors.accentGold.withValues(alpha: 0.2),
        width: 1,
      ),
    );
  }
}

/// Decorative lantern icon with glow effect.
class _LanternDecoration extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 40,
      height: 60,
      child: CustomPaint(
        painter: _LanternPainter(),
      ),
    );
  }
}

class _LanternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final centerX = size.width / 2;

    // Glow
    final glowPaint = Paint()
      ..color = AppColors.accentGold.withValues(alpha: 0.15)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);
    canvas.drawCircle(Offset(centerX, size.height * 0.4), 18, glowPaint);

    // Lantern body
    final bodyPaint = Paint()
      ..color = AppColors.accentGold.withValues(alpha: 0.8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    // Top hook
    canvas.drawLine(
      Offset(centerX, 4),
      Offset(centerX, 12),
      bodyPaint,
    );

    // Lantern dome
    final domeRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(centerX, size.height * 0.35),
        width: 20,
        height: 28,
      ),
      const Radius.circular(6),
    );
    canvas.drawRRect(domeRect, bodyPaint);

    // Inner glow line
    final innerPaint = Paint()
      ..color = AppColors.accentGold.withValues(alpha: 0.4)
      ..style = PaintingStyle.fill;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(centerX, size.height * 0.35),
          width: 14,
          height: 20,
        ),
        const Radius.circular(4),
      ),
      innerPaint,
    );

    // Bottom cap
    canvas.drawLine(
      Offset(centerX - 6, size.height * 0.56),
      Offset(centerX + 6, size.height * 0.56),
      bodyPaint,
    );

    // Bottom point
    canvas.drawLine(
      Offset(centerX, size.height * 0.56),
      Offset(centerX, size.height * 0.66),
      bodyPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
