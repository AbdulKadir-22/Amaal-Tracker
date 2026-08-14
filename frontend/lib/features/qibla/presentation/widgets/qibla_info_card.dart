import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../constants/assets/icon_assets.dart';

/// Top info card showing Qibla bearing summary, status text, and direction arrow.
class QiblaInfoCard extends StatelessWidget {
  final double qiblaBearing;
  final bool isFacingQibla;
  final String cardPrefix;
  final String cardSuffix;
  final String statusText;

  const QiblaInfoCard({
    super.key,
    required this.qiblaBearing,
    required this.isFacingQibla,
    required this.cardPrefix,
    required this.cardSuffix,
    required this.statusText,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.primaryMedium.withAlpha(40),
          width: 1.0,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 16,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // ── Kaaba Icon Container ──
          Container(
            width: 52,
            height: 52,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFF4F8F5),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: AppColors.primaryMedium.withAlpha(30),
              ),
            ),
            child: Image.asset(
              IconAssets.appIconForeground,
              errorBuilder: (context, error, stackTrace) => const Icon(
                Icons.mosque_rounded,
                color: AppColors.primaryLight,
                size: 28,
              ),
            ),
          ),

          const SizedBox(width: AppSpacing.md),

          // ── Text Info Column ──
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RichText(
                  text: TextSpan(
                    style: const TextStyle(
                      fontSize: 15,
                      color: AppColors.primaryDark,
                      fontWeight: FontWeight.w600,
                    ),
                    children: [
                      TextSpan(text: '$cardPrefix '),
                      TextSpan(
                        text: '${qiblaBearing.round()}°',
                        style: const TextStyle(
                          color: Color(0xFF10B981),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextSpan(text: ' $cardSuffix'),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isFacingQibla
                      ? statusText
                      : 'Rotate device to align needle with Qibla',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: AppSpacing.sm),

          // ── Right Arrow Direction Indicator Icon ──
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isFacingQibla
                  ? const Color(0xFF10B981)
                  : const Color(0xFFF0FDF4),
              border: Border.all(
                color: const Color(0xFF34D399).withAlpha(100),
              ),
            ),
            child: Icon(
              Icons.navigation_rounded,
              size: 20,
              color: isFacingQibla
                  ? AppColors.textPrimary
                  : const Color(0xFF07452E),
            ),
          ),
        ],
      ),
    );
  }
}
