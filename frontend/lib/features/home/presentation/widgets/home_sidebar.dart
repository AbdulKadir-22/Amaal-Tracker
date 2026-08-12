import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../constants/assets/icon_assets.dart';

/// Drawer sidebar for the Home screen.
/// Phase 1: only shows app branding + Settings item.
class HomeSidebar extends StatelessWidget {
  const HomeSidebar({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: AppColors.primaryDark,
      child: SafeArea(
        child: Column(
          children: [
            // ── App branding header ──
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 20.0,
                vertical: 24.0,
              ),
              child: Row(
                children: [
                  Image.asset(
                    IconAssets.appIconForeground,
                    width: 44,
                    height: 44,
                    errorBuilder: (context, error, stackTrace) => const Icon(
                      Icons.mosque_rounded,
                      color: AppColors.accentGold,
                      size: 44,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Amaal',
                        style: TextStyle(
                          fontFamily: 'PlayfairDisplay',
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                          height: 1.0,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'TRACKER',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: AppColors.accentGold,
                          letterSpacing: 6.0,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            Divider(
              color: Colors.white.withValues(alpha: 0.08),
              height: 1,
            ),

            const SizedBox(height: 8),

            // ── Settings ──
            ListTile(
              leading: const Icon(
                Icons.settings_rounded,
                color: AppColors.textSecondary,
                size: 22,
              ),
              title: const Text(
                'Settings',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
              onTap: () {
                Navigator.of(context).pop(); // close drawer
                // TODO: Phase 3 navigation — navigate to Settings screen
              },
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 20),
            ),

            const Spacer(),

            // TODO: Phase 2 will add Ramadan/Gender debug toggles here

            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Text(
                'v1.0.0',
                style: TextStyle(
                  color: AppColors.textMuted.withValues(alpha: 0.5),
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
