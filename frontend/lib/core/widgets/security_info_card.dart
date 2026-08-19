import 'package:flutter/material.dart';
import '../../app/localization/app_strings_localized.dart';
import '../../app/theme/app_colors.dart';

class SecurityInfoCard extends StatelessWidget {
  final LocalizedStrings localized;
  final String? title;
  final String? subtitle;
  final IconData icon;

  const SecurityInfoCard({
    super.key,
    required this.localized,
    this.title,
    this.subtitle,
    this.icon = Icons.shield_outlined,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0x22011C13),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0x33109B67)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0x33109B67),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              color: const Color(0xFF26B079),
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title ?? localized.privacyBoxTitle,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle ?? localized.privacyBoxSub,
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
