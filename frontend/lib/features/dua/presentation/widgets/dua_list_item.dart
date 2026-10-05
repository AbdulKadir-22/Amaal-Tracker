import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../app/theme/app_colors.dart';
import '../../domain/entities/dua_entity.dart';
import 'dua_category_card.dart';

class DuaListItem extends StatelessWidget {
  final DuaEntity dua;
  final String? categoryName;
  final bool isBookmarked;
  final bool isFavorited;
  final VoidCallback onTap;
  final VoidCallback onBookmarkTap;
  final VoidCallback onFavoriteTap;

  const DuaListItem({
    super.key,
    required this.dua,
    this.categoryName,
    required this.isBookmarked,
    required this.isFavorited,
    required this.onTap,
    required this.onBookmarkTap,
    required this.onFavoriteTap,
  });

  @override
  Widget build(BuildContext context) {
    final iconData = DuaCategoryCard.getIconData(categoryName ?? '');

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEFF3EF)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Leading Category Icon Box
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: RamadanColors.primaryDark,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  iconData,
                  color: Colors.white,
                  size: 22,
                ),
              ),

              const SizedBox(width: 12),

              // Title, Arabic, Translation & Tag Column
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title
                    Text(
                      dua.title,
                      style: GoogleFonts.inter(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF17352B),
                      ),
                    ),

                    const SizedBox(height: 4),

                    // Arabic Snippet
                    if (dua.arabicText.isNotEmpty)
                      Text(
                        dua.arabicText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textDirection: TextDirection.rtl,
                        style: GoogleFonts.amiri(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF235541),
                        ),
                      ),

                    const SizedBox(height: 4),

                    // Translation Snippet
                    Text(
                      dua.translation,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: const Color(0xFF6B7C73),
                        height: 1.3,
                      ),
                    ),

                    if (categoryName != null && categoryName!.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF7F1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          categoryName!,
                          style: GoogleFonts.inter(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF287948),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(width: 8),

              // Trailing Action Buttons Column / Row
              Column(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Bookmark Toggle Button
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          onBookmarkTap();
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(4.0),
                          child: Icon(
                            isBookmarked
                                ? Icons.bookmark_rounded
                                : Icons.bookmark_border_rounded,
                            color: isBookmarked
                                ? RamadanColors.primaryDark
                                : const Color(0xFF98A69F),
                            size: 20,
                          ),
                        ),
                      ),

                      const SizedBox(width: 4),

                      // Favorite Toggle Button
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          onFavoriteTap();
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(4.0),
                          child: Icon(
                            isFavorited
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            color: isFavorited ? Colors.redAccent : const Color(0xFF98A69F),
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: Color(0xFFB0BEB7),
                    size: 20,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
