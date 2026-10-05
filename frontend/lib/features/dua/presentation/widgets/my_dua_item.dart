import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../domain/entities/dua_entity.dart';
import 'dua_category_card.dart';

class MyDuaItem extends StatelessWidget {
  final DuaEntity dua;
  final String? categoryName;
  final VoidCallback onTap;

  const MyDuaItem({
    super.key,
    required this.dua,
    this.categoryName,
    required this.onTap,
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
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Leading Category Icon Box
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F7F4),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  iconData,
                  color: const Color(0xFF17352B),
                  size: 22,
                ),
              ),

              const SizedBox(width: 12),

              // Title, Arabic & Tag Column
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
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

                    const SizedBox(height: 3),

                    // Arabic Snippet
                    if (dua.arabicText.isNotEmpty)
                      Text(
                        dua.arabicText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textDirection: TextDirection.rtl,
                        style: GoogleFonts.amiri(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF235541),
                        ),
                      ),

                    if (categoryName != null && categoryName!.isNotEmpty) ...[
                      const SizedBox(height: 6),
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

              // Chevron Right
              const Icon(
                Icons.chevron_right_rounded,
                color: Color(0xFFB0BEB7),
                size: 22,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
