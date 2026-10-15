import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../app/localization/app_strings_localized.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../constants/enums/app_language.dart';
import '../../domain/models/ibadah_progress.dart';
import 'ibadah_progress_tile.dart';

/// Card containing the 5 canonical ibadah progress rows in fixed order:
/// Salah, Quran, Dhikr, Duas, Habits.
///
/// Features a section header with trailing "View Details >" link.
class IbadahProgressSection extends StatelessWidget {
  final List<IbadahProgress> items;
  final ValueChanged<IbadahType> onTileTap;
  final VoidCallback onViewDetailsTap;

  const IbadahProgressSection({
    super.key,
    required this.items,
    required this.onTileTap,
    required this.onViewDetailsTap,
  });

  @override
  Widget build(BuildContext context) {
    final strings = LocalizedStrings.of(AppLanguage.english);

    // Canonical order enforcement
    final order = [
      IbadahType.salah,
      IbadahType.quran,
      IbadahType.dhikr,
      IbadahType.duas,
      IbadahType.habits,
    ];

    final itemMap = {for (final item in items) item.type: item};

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.surfaceBorder.withValues(alpha: 0.8),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Section Header: "Ibadah Progress" + "View Details >"
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                strings.ibadahProgress,
                style: GoogleFonts.playfairDisplay(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.onSurfaceStrong,
                ),
              ),
              Semantics(
                button: true,
                label: 'View detailed ibadah progress',
                child: InkWell(
                  onTap: onViewDetailsTap,
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 4,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          strings.viewDetails,
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primaryLight,
                          ),
                        ),
                        const SizedBox(width: 2),
                        const Icon(
                          Icons.chevron_right_rounded,
                          size: 16,
                          color: AppColors.primaryLight,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.sm),

          // 2. Canonical List of 5 Ibadah Rows
          ...order.map((type) {
            final progress = itemMap[type] ??
                IbadahProgress(
                  type: type,
                  completed: 0,
                  target: 0,
                  unit: _defaultUnit(type),
                );

            return IbadahProgressTile(
              progress: progress,
              onTap: () => onTileTap(type),
            );
          }),
        ],
      ),
    );
  }

  IbadahUnit _defaultUnit(IbadahType type) {
    switch (type) {
      case IbadahType.salah:
        return IbadahUnit.prayers;
      case IbadahType.quran:
        return IbadahUnit.pages;
      case IbadahType.dhikr:
        return IbadahUnit.count;
      case IbadahType.duas:
        return IbadahUnit.duas;
      case IbadahType.habits:
        return IbadahUnit.habits;
    }
  }
}
