import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';

class AuthInfoCard extends StatelessWidget {
  final String text;
  final IconData icon;

  const AuthInfoCard({
    super.key,
    required this.text,
    this.icon = Icons.info_outline_rounded,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: text,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0x33011C13),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0x33109B67)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: const Color(0x33E5C158),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: AppColors.accentGold,
                size: 18,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                text,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 12.5,
                  height: 1.35,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
