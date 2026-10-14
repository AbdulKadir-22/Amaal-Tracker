import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../domain/entities/ayah_entity.dart';
import '../../domain/entities/surah_entity.dart';
import 'ayah_end_marker.dart';

class AyahCard extends StatelessWidget {
  final AyahEntity ayah;
  final SurahEntity? surah;
  final double fontSize;
  final bool showTranslation;
  final bool isHighlighted;
  final VoidCallback onActionMenu;
  final VoidCallback? onTap;

  const AyahCard({
    super.key,
    required this.ayah,
    this.surah,
    this.fontSize = 24.0,
    this.showTranslation = true,
    this.isHighlighted = false,
    required this.onActionMenu,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final surahName = surah?.nameTransliteration ?? 'Surah ${ayah.surahId}';
    final refString = '($surahName: ${ayah.surahId}:${ayah.ayahNumber})';

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: isHighlighted
            ? const Color(0xFFF3EFE0) // Soft golden/olive highlight
            : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isHighlighted
              ? const Color(0xFFC7B376)
              : AppColors.surfaceBorder,
          width: isHighlighted ? 1.5 : 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: InkWell(
        onTap: onTap,
        onLongPress: onActionMenu,
        borderRadius: BorderRadius.circular(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Top Row: Ayah number ornament + Arabic text + menu button
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Ayah-number ornament
                AyahEndMarker(
                  ayahNumber: ayah.ayahNumber,
                  size: 32,
                  borderColor: const Color(0xFF5A7256),
                  textColor: const Color(0xFF2E3A2F),
                ),
                const SizedBox(width: 12),

                // Arabic Text
                Expanded(
                  child: Text(
                    ayah.textArabic,
                    textDirection: TextDirection.rtl,
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      fontFamily: 'AmiriQuran',
                      fontSize: fontSize,
                      fontWeight: FontWeight.bold,
                      color: AppColors.onSurfaceStrong,
                      height: 1.8,
                    ),
                  ),
                ),
                const SizedBox(width: 6),

                // Three dots menu
                IconButton(
                  icon: const Icon(
                    Icons.more_vert_rounded,
                    color: AppColors.onSurfaceMuted,
                    size: 20,
                  ),
                  onPressed: onActionMenu,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  splashRadius: 18,
                ),
              ],
            ),

            // Translation (if enabled and present)
            if (showTranslation && ayah.translation != null && ayah.translation!.isNotEmpty) ...[
              const SizedBox(height: 14),
              Text(
                ayah.translation!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: AppColors.onSurfaceSubtle,
                  height: 1.5,
                ),
              ),
            ],

            const SizedBox(height: 12),

            // Green Reference Line: (Al-Baqarah: 2:1)
            Center(
              child: Text(
                refString,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF2E633B),
                  letterSpacing: 0.2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
