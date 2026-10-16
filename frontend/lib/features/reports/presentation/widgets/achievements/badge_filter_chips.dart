import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../../app/theme/app_colors.dart';
import '../../../domain/models/badge_category.dart';

/// Horizontally scrollable category filter chips for badges.
class BadgeFilterChips extends StatelessWidget {
  final BadgeCategory selectedCategory;
  final ValueChanged<BadgeCategory> onCategorySelected;

  const BadgeFilterChips({
    super.key,
    required this.selectedCategory,
    required this.onCategorySelected,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: BadgeCategory.values.map((cat) {
          final isSelected = cat == selectedCategory;
          final label = _labelForCategory(cat);

          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Semantics(
              button: true,
              selected: isSelected,
              label: '$label category filter',
              child: InkWell(
                onTap: () => onCategorySelected(cat),
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 38, minWidth: 54),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primaryDark
                        : AppColors.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.primaryDark
                          : AppColors.surfaceBorder,
                      width: 1,
                    ),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: AppColors.primaryDark.withValues(alpha: 0.2),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ]
                        : null,
                  ),
                  child: Center(
                    child: Text(
                      label,
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                        color: isSelected
                            ? Colors.white
                            : AppColors.onSurfaceMuted,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  String _labelForCategory(BadgeCategory cat) {
    switch (cat) {
      case BadgeCategory.all:
        return 'All';
      case BadgeCategory.salah:
        return 'Salah';
      case BadgeCategory.quran:
        return 'Quran';
      case BadgeCategory.dhikr:
        return 'Dhikr';
      case BadgeCategory.consistency:
        return 'Consistency';
      case BadgeCategory.special:
        return 'Special';
    }
  }
}
