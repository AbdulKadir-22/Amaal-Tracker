import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../domain/entities/dua_entity.dart';
import 'dua_category_card.dart';

class DuaDetailCard extends StatelessWidget {
  final DuaEntity dua;
  final String? categoryName;

  const DuaDetailCard({
    super.key,
    required this.dua,
    this.categoryName,
  });

  @override
  Widget build(BuildContext context) {
    final iconData = DuaCategoryCard.getIconData(categoryName ?? '');

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFEFF3EF)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title
          Text(
            dua.title,
            style: GoogleFonts.playfairDisplay(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF17352B),
              letterSpacing: 0.2,
            ),
          ),

          if (categoryName != null && categoryName!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFEFF7F1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(iconData, size: 13, color: const Color(0xFF287948)),
                  const SizedBox(width: 5),
                  Text(
                    categoryName!,
                    style: GoogleFonts.inter(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF287948),
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 20),

          // Arabic Text Block
          if (dua.arabicText.isNotEmpty) ...[
            Container(
              width: double.infinity,
              alignment: Alignment.centerRight,
              child: Text(
                dua.arabicText,
                textDirection: TextDirection.rtl,
                textAlign: TextAlign.right,
                style: GoogleFonts.amiri(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF17352B),
                  height: 1.8,
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Divider(color: Color(0xFFEAF0EB), thickness: 1),
            const SizedBox(height: 16),
          ],

          // Transliteration
          if (dua.transliteration != null && dua.transliteration!.isNotEmpty) ...[
            Text(
              dua.transliteration!,
              style: GoogleFonts.inter(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                fontStyle: FontStyle.italic,
                color: const Color(0xFF236544),
                height: 1.45,
              ),
            ),
            const SizedBox(height: 12),
          ],

          // Translation
          if (dua.translation.isNotEmpty)
            Text(
              dua.translation,
              style: GoogleFonts.inter(
                fontSize: 13.5,
                fontWeight: FontWeight.w400,
                color: const Color(0xFF42564C),
                height: 1.5,
              ),
            ),

          // Reference if present
          if (dua.reference != null && dua.reference!.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(
              '[ Reference: ${dua.reference} ]',
              style: GoogleFonts.inter(
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF8BA095),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
