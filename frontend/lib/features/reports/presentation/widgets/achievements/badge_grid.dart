import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../../app/theme/app_colors.dart';
import '../../../domain/models/badge_item.dart';
import 'badge_detail_sheet.dart';
import 'hexagon_badge_widget.dart';

/// Responsive grid displaying badges in 4 columns.
class BadgeGrid extends StatelessWidget {
  final List<BadgeItem> badges;
  final int? maxItems;

  const BadgeGrid({
    super.key,
    required this.badges,
    this.maxItems,
  });

  @override
  Widget build(BuildContext context) {
    final displayBadges = maxItems != null ? badges.take(maxItems!).toList() : badges;

    if (displayBadges.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Center(
          child: Text(
            'No badges in this category yet.',
            style: GoogleFonts.inter(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppColors.onSurfaceMuted,
            ),
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        // 4 columns on standard phones; on very narrow screen (<340) gracefully 3 or 4
        final crossAxisCount = constraints.maxWidth < 300 ? 3 : 4;
        final itemWidth = (constraints.maxWidth - (crossAxisCount - 1) * 8) / crossAxisCount;

        return Wrap(
          spacing: 8,
          runSpacing: 16,
          alignment: WrapAlignment.start,
          children: displayBadges.map((badge) {
            return SizedBox(
              width: itemWidth,
              child: _BadgeTile(badge: badge),
            );
          }).toList(),
        );
      },
    );
  }
}

class _BadgeTile extends StatelessWidget {
  final BadgeItem badge;

  const _BadgeTile({required this.badge});

  @override
  Widget build(BuildContext context) {
    final def = badge.definition;
    final semanticLabel =
        '${def.displayTitle} ${def.displayCategory} badge, ${badge.isEarned ? "earned" : "locked"}. Tap for details.';

    return Semantics(
      button: true,
      label: semanticLabel,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => BadgeDetailSheet.show(context, badge),
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                HexagonBadgeWidget(
                  icon: def.icon,
                  isEarned: badge.isEarned,
                  size: 56,
                ),
                const SizedBox(height: 6),
                Text(
                  def.displayTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.onSurface,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  def.displayCategory,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.inter(
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    color: AppColors.onSurfaceMuted,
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
