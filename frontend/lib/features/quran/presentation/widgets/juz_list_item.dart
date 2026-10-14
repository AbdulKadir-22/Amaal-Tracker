import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../app/theme/app_colors.dart';
import '../../domain/entities/juz_entity.dart';

/// Single row item representing a Juz in the browse list.
///
/// Shows Juz number, start/end surah and ayah reference, and starting page.
/// Predictable 72px item extent for smooth list scrolling.
class JuzListItem extends StatelessWidget {
  final JuzEntity juz;
  final String startSurahName;
  final String? endSurahName;
  final VoidCallback onTap;
  final String juzLabel;
  final String pageLabel;
  final String startsAtLabel;

  const JuzListItem({
    super.key,
    required this.juz,
    required this.startSurahName,
    this.endSurahName,
    required this.onTap,
    required this.juzLabel,
    required this.pageLabel,
    required this.startsAtLabel,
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
            // ── Juz Number Badge ──
            Container(
              width: 36,
              height: 36,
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
                '${juz.id}',
                style: GoogleFonts.inter(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF16A34A),
                ),
              ),
            ),

            const SizedBox(width: 14),

            // ── Juz Title & Metadata ──
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$juzLabel ${juz.id}',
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
                    '$startsAtLabel $startSurahName ${juz.startSurahId}:${juz.startAyahNumber} • $pageLabel ${juz.startPage}',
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

            // ── Trailing Chevron ──
            const Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: Color(0xFFCBD5E1),
            ),
          ],
        ),
      ),
    );
  }
}
