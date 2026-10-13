import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_typography.dart';
import '../../domain/entities/surah_entity.dart';

/// Single row item representing a Surah in the browse list.
///
/// Designed to match the design aesthetics with fixed height (72px)
/// for high-performance scrolling across all 114 Surahs.
class SurahListItem extends StatelessWidget {
  final SurahEntity surah;
  final VoidCallback onTap;
  final VoidCallback? onBookmarkTap;
  final String ayahCountLabel;
  final String revelationTypeLabel;

  const SurahListItem({
    super.key,
    required this.surah,
    required this.onTap,
    this.onBookmarkTap,
    required this.ayahCountLabel,
    required this.revelationTypeLabel,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        height: 72,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: const BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: Color(0xFFF1F5F9),
              width: 1,
            ),
          ),
        ),
        child: Row(
          children: [
            // ── Surah Number Badge ──
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: const Color(0xFFF0FDF4),
                shape: BoxShape.circle,
                border: Border.all(
                  color: const Color(0xFFDCFCE7),
                  width: 1,
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                '${surah.id}',
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF16A34A),
                ),
              ),
            ),

            const SizedBox(width: 8),

            // ── Arabic Calligraphy Name Circle ──
            Container(
              width: 42,
              height: 42,
              decoration: const BoxDecoration(
                color: Color(0xFFF8FAFC),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Padding(
                  padding: const EdgeInsets.all(4.0),
                  child: Text(
                    surah.nameArabic,
                    textDirection: TextDirection.rtl,
                    style: AppTypography.arabicBody.copyWith(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF15803D),
                      height: 1.2,
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(width: 12),

            // ── Transliteration & Metadata ──
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    surah.nameTransliteration,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.onSurfaceStrong,
                      letterSpacing: -0.1,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${surah.ayahCount} $ayahCountLabel • $revelationTypeLabel',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppColors.onSurfaceMuted,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 8),

            // ── Actions: Bookmark & Chevron ──
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                GestureDetector(
                  onTap: onBookmarkTap,
                  behavior: HitTestBehavior.opaque,
                  child: const Padding(
                    padding: EdgeInsets.all(4.0),
                    child: Icon(
                      Icons.bookmark_outline_rounded,
                      size: 20,
                      color: Color(0xFF16A34A),
                    ),
                  ),
                ),
                const SizedBox(width: 2),
                const Icon(
                  Icons.chevron_right_rounded,
                  size: 20,
                  color: Color(0xFFCBD5E1),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
