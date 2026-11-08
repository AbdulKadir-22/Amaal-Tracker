import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../domain/entities/dua_entity.dart';
import 'my_dua_item.dart';

class MyDuaList extends StatelessWidget {
  final List<DuaEntity> duas;
  final Map<String, String> categoryNames;
  final void Function(DuaEntity dua) onDuaTap;
  final String emptyMessage;
  final Widget? headerActionCard;

  const MyDuaList({
    super.key,
    required this.duas,
    required this.categoryNames,
    required this.onDuaTap,
    this.emptyMessage = 'No duas found in this section.',
    this.headerActionCard,
  });

  @override
  Widget build(BuildContext context) {
    if (duas.isEmpty) {
      return Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFEFF3EF)),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: const BoxDecoration(
                    color: Color(0xFFEFF7F1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.bookmark_outline_rounded,
                    color: Color(0xFF287948),
                    size: 28,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  emptyMessage,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: const Color(0xFF6B7C73),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          if (headerActionCard != null) ...[
            const SizedBox(height: 16),
            headerActionCard!,
          ],
        ],
      );
    }

    return Column(
      children: [
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: duas.length,
          itemBuilder: (context, index) {
            final dua = duas[index];
            final categoryName = categoryNames[dua.categoryId];

            return MyDuaItem(
              dua: dua,
              categoryName: categoryName,
              onTap: () => onDuaTap(dua),
            );
          },
        ),
        if (headerActionCard != null) ...[
          const SizedBox(height: 4),
          headerActionCard!,
        ],
      ],
    );
  }
}
