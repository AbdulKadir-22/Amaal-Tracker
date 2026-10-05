import 'package:flutter/material.dart';

/// Reusable section header with a title, optional badge, and optional trailing action.
class SectionHeaderWidget extends StatelessWidget {
  final String title;
  final Color titleColor;
  final String? badgeLabel;
  final Color? badgeTextColor;
  final Color? badgeBgColor;
  final Widget? trailing;
  final IconData? titlePrefixIcon;
  final Color? prefixIconColor;

  const SectionHeaderWidget({
    super.key,
    required this.title,
    required this.titleColor,
    this.badgeLabel,
    this.badgeTextColor,
    this.badgeBgColor,
    this.trailing,
    this.titlePrefixIcon,
    this.prefixIconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4.0),
      child: Row(
        children: [
          // Optional prefix icon (e.g. info icon)
          if (titlePrefixIcon != null) ...[
            Icon(titlePrefixIcon!, color: prefixIconColor, size: 14),
            const SizedBox(width: 4),
          ],

          // Title
          Text(
            title,
            style: TextStyle(
              color: titleColor,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),

          // Optional badge
          if (badgeLabel != null) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: badgeBgColor ?? Colors.grey.shade200,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                badgeLabel!,
                style: TextStyle(
                  color: badgeTextColor ?? Colors.grey.shade700,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],

          const Spacer(),

          // Optional trailing widget (e.g. "View All" button)
          ?trailing,
        ],
      ),
    );
  }
}
