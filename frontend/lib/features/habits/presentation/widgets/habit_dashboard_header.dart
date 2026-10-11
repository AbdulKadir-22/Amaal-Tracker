import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../home/presentation/widgets/home_app_bar.dart';

class HabitDashboardHeader extends StatelessWidget {
  final VoidCallback? onNotificationTap;

  const HabitDashboardHeader({super.key, this.onNotificationTap});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Standard App Bar (Menu / Amaal Tracker Logo / Notification Bell) ──
        const HomeAppBar(isDark: true),

        const SizedBox(height: AppSpacing.sm),

        // ── Title + Subtitle + Crescent Mosque Illustration ──
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Title and Subtitle
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      'My Habits',
                      style: TextStyle(
                        fontFamily: 'PlayfairDisplay',
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        letterSpacing: 0.2,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Small consistent steps lead to a better you.',
                      style: TextStyle(
                        color: Color(0xFFD1FAE5),
                        fontSize: 12.5,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: AppSpacing.sm),

              // Decorative crescent + mosque silhouette illustration badge
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.accentGold.withValues(alpha: 0.25),
                      Colors.transparent,
                    ],
                  ),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Crescent Moon
                    Positioned(
                      top: 10,
                      right: 14,
                      child: Icon(
                        Icons.nightlight_round,
                        color: AppColors.goldLight,
                        size: 26,
                      ),
                    ),
                    // Mosque Silhouette
                    Positioned(
                      bottom: 8,
                      child: Icon(
                        Icons.mosque_rounded,
                        color: Colors.white.withValues(alpha: 0.85),
                        size: 38,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
