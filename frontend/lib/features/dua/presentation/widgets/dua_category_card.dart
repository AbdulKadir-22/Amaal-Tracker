import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../app/theme/app_colors.dart';
import '../../domain/entities/category_entity.dart';

class DuaCategoryCard extends StatelessWidget {
  final CategoryEntity category;
  final bool compact;
  final VoidCallback? onTap;

  const DuaCategoryCard({
    super.key,
    required this.category,
    this.compact = false,
    this.onTap,
  });

  static IconData getIconData(String iconKey) {
    final key = iconKey.toLowerCase().trim();
    if (key.contains('sun') || key.contains('morning') || key.contains('evening')) {
      return Icons.wb_sunny_outlined;
    } else if (key.contains('salah') || key.contains('prayer') || key.contains('after')) {
      return Icons.accessibility_new_rounded;
    } else if (key.contains('daily') || key.contains('book')) {
      return Icons.menu_book_rounded;
    } else if (key.contains('protect') || key.contains('shield')) {
      return Icons.shield_outlined;
    } else if (key.contains('forgive') || key.contains('hands')) {
      return Icons.pan_tool_outlined;
    } else if (key.contains('guide') || key.contains('compass') || key.contains('sign')) {
      return Icons.explore_outlined;
    } else if (key.contains('travel') || key.contains('flight') || key.contains('plane')) {
      return Icons.flight_takeoff_rounded;
    } else if (key.contains('health') || key.contains('heart')) {
      return Icons.favorite_outline;
    } else if (key.contains('ramadan') || key.contains('moon') || key.contains('crescent')) {
      return Icons.nightlight_round;
    } else if (key.contains('food') || key.contains('eat') || key.contains('utensil')) {
      return Icons.restaurant_rounded;
    } else if (key.contains('sleep') || key.contains('bed')) {
      return Icons.bedtime_outlined;
    } else if (key.contains('family') || key.contains('user') || key.contains('people')) {
      return Icons.people_outline;
    } else if (key.contains('gratitude') || key.contains('sparkle')) {
      return Icons.auto_awesome_outlined;
    } else if (key.contains('shukr') || key.contains('star')) {
      return Icons.star_outline;
    } else if (key.contains('hajj') || key.contains('umrah') || key.contains('mosque')) {
      return Icons.mosque_outlined;
    }
    return Icons.grid_view_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final iconData = getIconData(category.iconKey);

    if (compact) {
      return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFFF3F7F4),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFFE2EDE5)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: const BoxDecoration(
                  color: Color(0xFFE3EFE6),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  iconData,
                  size: 15,
                  color: RamadanColors.primaryDark,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                category.name,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF17352B),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAF8),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE8EFE9)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                color: Color(0xFFE4EFE6),
                shape: BoxShape.circle,
              ),
              child: Icon(
                iconData,
                color: RamadanColors.primaryDark,
                size: 22,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              category.name,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.inter(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF17352B),
                height: 1.2,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${category.duaCount} Duas',
              style: GoogleFonts.inter(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF2E7D52),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
