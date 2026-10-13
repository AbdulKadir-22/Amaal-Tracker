import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_typography.dart';
import '../../domain/entities/ayah_entity.dart';

/// Card displaying the Verse of the Day with Arabic script, translation,
/// Surah/Ayah reference, decorative lantern illustration, and share action.
class VerseOfTheDayCard extends StatelessWidget {
  final AyahEntity? verse;
  final String surahName;
  final bool isLoading;
  final VoidCallback onTap;
  final VoidCallback onShare;
  final String title;
  final String readMoreLabel;

  const VerseOfTheDayCard({
    super.key,
    required this.verse,
    required this.surahName,
    this.isLoading = false,
    required this.onTap,
    required this.onShare,
    required this.title,
    required this.readMoreLabel,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: _cardDecoration(),
        child: const Center(
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: Color(0xFF16A34A),
            ),
          ),
        ),
      );
    }

    if (verse == null) {
      return const SizedBox.shrink();
    }

    final isLongArabic = verse!.textArabic.length > 140;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: _cardDecoration(),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Left: Decorative Lantern Illustration ──
            Container(
              width: 58,
              height: 76,
              decoration: BoxDecoration(
                color: const Color(0xFFFFFDF5),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: const Color(0xFFFEF3C7),
                  width: 1,
                ),
              ),
              child: CustomPaint(
                painter: _LanternArtPainter(),
              ),
            ),

            const SizedBox(width: 14),

            // ── Right: Verse Details ──
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Header Row: Diamond Icon + Title + Share Button
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            const Text(
                              '◆',
                              style: TextStyle(
                                color: Color(0xFF16A34A),
                                fontSize: 10,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF16A34A),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: onShare,
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: const Color(0xFFE2E8F0),
                              width: 1,
                            ),
                          ),
                          child: const Icon(
                            Icons.share_outlined,
                            size: 16,
                            color: AppColors.onSurfaceMuted,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  // Arabic Text
                  Text(
                    verse!.textArabic,
                    textAlign: TextAlign.center,
                    textDirection: TextDirection.rtl,
                    maxLines: isLongArabic ? 3 : null,
                    overflow:
                        isLongArabic ? TextOverflow.ellipsis : TextOverflow.visible,
                    style: AppTypography.arabicBody.copyWith(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                      color: AppColors.onSurfaceStrong,
                      height: 1.7,
                    ),
                  ),

                  if (isLongArabic) ...[
                    const SizedBox(height: 4),
                    Text(
                      readMoreLabel,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF16A34A),
                      ),
                    ),
                  ],

                  // Translation
                  if (verse!.translation != null &&
                      verse!.translation!.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      '"${verse!.translation}"',
                      textAlign: TextAlign.center,
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontStyle: FontStyle.italic,
                        color: AppColors.onSurfaceMuted,
                        height: 1.45,
                      ),
                    ),
                  ],

                  // Reference (Surah Name SurahId:AyahNumber)
                  const SizedBox(height: 8),
                  Text(
                    '($surahName ${verse!.surahId}:${verse!.ayahNumber})',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF16A34A),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: const Color(0xFFFCFDF9),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(
        color: const Color(0xFFFDE68A),
        width: 1,
      ),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.02),
          blurRadius: 8,
          offset: const Offset(0, 2),
        ),
      ],
    );
  }
}

class _LanternArtPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final centerX = size.width / 2;

    // Warm radial illumination
    final glowPaint = Paint()
      ..color = const Color(0xFFFEF3C7)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
    canvas.drawCircle(Offset(centerX, size.height * 0.45), 20, glowPaint);

    final lanternPaint = Paint()
      ..color = const Color(0xFFD97706)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;

    // Top loop
    canvas.drawCircle(Offset(centerX, 12), 4, lanternPaint);

    // Lantern dome
    final path = Path()
      ..moveTo(centerX - 10, 24)
      ..quadraticBezierTo(centerX, 18, centerX + 10, 24)
      ..lineTo(centerX + 8, 48)
      ..quadraticBezierTo(centerX, 54, centerX - 8, 48)
      ..close();
    canvas.drawPath(path, lanternPaint);

    // Inner warm light
    final lightPaint = Paint()
      ..color = const Color(0xFFFBBF24).withValues(alpha: 0.6)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(centerX, 36), 6, lightPaint);

    // Base tassel/accent
    canvas.drawLine(
      Offset(centerX, 52),
      Offset(centerX, 60),
      lanternPaint,
    );

    // Subtle decorative leaves
    final leafPaint = Paint()
      ..color = const Color(0xFF16A34A).withValues(alpha: 0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(centerX - 12, 58),
        width: 10,
        height: 14,
      ),
      0,
      2.5,
      false,
      leafPaint,
    );
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(centerX + 12, 58),
        width: 10,
        height: 14,
      ),
      0.6,
      2.5,
      false,
      leafPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
