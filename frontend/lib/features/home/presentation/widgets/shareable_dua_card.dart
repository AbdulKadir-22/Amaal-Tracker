import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../dua/domain/entities/dua_entity.dart';

/// Shareable 4:5 card layout for Dua of the Day exports.
class ShareableDuaCard extends StatelessWidget {
  final GlobalKey boundaryKey;
  final DuaEntity dua;

  const ShareableDuaCard({
    super.key,
    required this.boundaryKey,
    required this.dua,
  });

  @override
  Widget build(BuildContext context) {
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(
        textScaler: const TextScaler.linear(1.0),
      ),
      child: RepaintBoundary(
        key: boundaryKey,
        child: AspectRatio(
          aspectRatio: 4 / 5,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: const LinearGradient(
                colors: [Color(0xFF07271B), Color(0xFF0C3B29), Color(0xFF082218)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              border: Border.all(
                color: AppColors.accentGold.withValues(alpha: 0.35),
                width: 1.5,
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x33000000),
                  blurRadius: 20,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            child: Stack(
              children: [
                // Top corner ornamental accents
                Positioned(
                  top: 14,
                  left: 14,
                  child: Text(
                    '✦',
                    style: TextStyle(
                      color: AppColors.accentGold.withValues(alpha: 0.5),
                      fontSize: 16,
                    ),
                  ),
                ),
                Positioned(
                  top: 14,
                  right: 14,
                  child: Text(
                    '✦',
                    style: TextStyle(
                      color: AppColors.accentGold.withValues(alpha: 0.5),
                      fontSize: 16,
                    ),
                  ),
                ),

                // Main Content
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 26),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Header: App Title + Dua of the Day Badge
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                            decoration: BoxDecoration(
                              color: AppColors.accentGold.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: AppColors.accentGold.withValues(alpha: 0.4),
                                width: 1,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.auto_awesome,
                                  color: AppColors.accentGold,
                                  size: 14,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'DUA OF THE DAY',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.accentGold,
                                    letterSpacing: 2.0,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      if (dua.title.isNotEmpty)
                        Text(
                          dua.title,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.playfairDisplay(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),

                      const Spacer(),

                      // Arabic Text
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppColors.accentGold.withValues(alpha: 0.2),
                            width: 1,
                          ),
                        ),
                        child: Text(
                          dua.arabicText,
                          textAlign: TextAlign.center,
                          textDirection: TextDirection.rtl,
                          style: GoogleFonts.amiri(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFFFDE68A), // Light gold
                            height: 1.8,
                          ),
                        ),
                      ),

                      const SizedBox(height: 14),

                      // Translation
                      Text(
                        '"${dua.translation}"',
                        textAlign: TextAlign.center,
                        maxLines: 4,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.inter(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w400,
                          fontStyle: FontStyle.italic,
                          color: Colors.white.withValues(alpha: 0.9),
                          height: 1.45,
                        ),
                      ),

                      // Reference
                      if (dua.reference != null && dua.reference!.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          '— ${dua.reference}',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.accentGold,
                          ),
                        ),
                      ],

                      const Spacer(),

                      // Footer: Amaal Branding
                      Container(
                        padding: const EdgeInsets.only(top: 10),
                        decoration: BoxDecoration(
                          border: Border(
                            top: BorderSide(
                              color: Colors.white.withValues(alpha: 0.12),
                              width: 1,
                            ),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.mosque_rounded,
                                  color: AppColors.accentGold,
                                  size: 16,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Amaal Tracker',
                                  style: GoogleFonts.playfairDisplay(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                            Text(
                              'Track • Reflect • Growth',
                              style: GoogleFonts.inter(
                                fontSize: 10,
                                fontWeight: FontWeight.w500,
                                color: AppColors.accentGold.withValues(alpha: 0.8),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
