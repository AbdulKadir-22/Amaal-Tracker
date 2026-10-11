import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_colors.dart';

/// Small 3-column ibadah tile used in Menstrual Mode, Ramadan Mode, and Default Mode.
/// Shows an icon, title, subtitle, and optional chevron for navigation.
class IbadahSmallTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String? route;
  final IbadahSmallTileStyle style;

  const IbadahSmallTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.route,
    this.style = IbadahSmallTileStyle.defaultStyle,
  });

  @override
  Widget build(BuildContext context) {
    final Color iconColor;
    final Color titleColor;
    final Color subtitleColor;
    final Color bgColor;
    final Color borderColor;
    final Color chevronColor;

    switch (style) {
      case IbadahSmallTileStyle.menstrual:
        iconColor = MenstrualColors.menstrual;
        titleColor = MenstrualColors.menstrualTextPrimary;
        subtitleColor = MenstrualColors.menstrualTextSecondary;
        bgColor = Colors.white;
        borderColor = MenstrualColors.menstrualBorder.withValues(alpha: 0.4);
        chevronColor = MenstrualColors.menstrualDisabledText;
        break;
      case IbadahSmallTileStyle.ramadan:
        iconColor = RamadanColors.primary;
        titleColor = RamadanColors.textPrimary;
        subtitleColor = RamadanColors.textSecondary;
        bgColor = RamadanColors.cardBackground;
        borderColor = RamadanColors.border.withValues(alpha: 0.5);
        chevronColor = RamadanColors.textMuted;
        break;
      case IbadahSmallTileStyle.defaultStyle:
        iconColor = AppColors.primaryLight;
        titleColor = const Color(0xFF17352B);
        subtitleColor = const Color(0xFF53665D);
        bgColor = Colors.white;
        borderColor = Colors.grey.shade200;
        chevronColor = Colors.grey.shade400;
        break;
    }

    return GestureDetector(
      onTap: () {
        if (route != null) {
          context.push(route!);
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: borderColor, width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(icon, color: iconColor, size: 20),
                Icon(
                  Icons.chevron_right_rounded,
                  color: chevronColor,
                  size: 14,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: titleColor,
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: subtitleColor, fontSize: 9.5),
            ),
          ],
        ),
      ),
    );
  }
}

enum IbadahSmallTileStyle { defaultStyle, menstrual, ramadan }
