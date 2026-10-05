import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../domain/entities/custom_dua_entity.dart';

class DuaSaveTargetSelector extends StatelessWidget {
  final SaveTarget selected;
  final ValueChanged<SaveTarget> onChanged;

  const DuaSaveTargetSelector({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _buildTargetCard(
            target: SaveTarget.myDuas,
            title: 'My Duas',
            subtitle: 'Save to your personal duas',
            icon: Icons.bookmark_border_rounded,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildTargetCard(
            target: SaveTarget.bookmarks,
            title: 'Bookmarks',
            subtitle: 'Save to bookmarks',
            icon: Icons.bookmark_border_rounded,
          ),
        ),
      ],
    );
  }

  Widget _buildTargetCard({
    required SaveTarget target,
    required String title,
    required String subtitle,
    required IconData icon,
  }) {
    final isSelected = selected == target;

    return InkWell(
      onTap: () => onChanged(target),
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFF0F7F2) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? const Color(0xFF287948) : const Color(0xFFE2E8E4),
            width: isSelected ? 1.5 : 1.0,
          ),
        ),
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE2F0E6),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    icon,
                    color: const Color(0xFF17352B),
                    size: 18,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  title,
                  style: GoogleFonts.inter(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF17352B),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: GoogleFonts.inter(
                    fontSize: 10.5,
                    color: const Color(0xFF6B7C73),
                  ),
                ),
              ],
            ),
            if (isSelected)
              const Positioned(
                top: 0,
                right: 0,
                child: Icon(
                  Icons.check_circle_rounded,
                  color: Color(0xFF287948),
                  size: 20,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
