import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';

/// Reusable header for screens in the Progress module (Overview, Reports, Prayer, etc.).
///
/// Displays a top circular hamburger menu button and title/subtitle text
/// over the shared [ModuleBackground] mosque/night scene.
class ProgressSectionHeader extends StatelessWidget {
  /// Primary screen heading (e.g. "Reports", "Progress").
  final String title;

  /// Explanatory tagline or spiritual reflection.
  final String subtitle;

  /// Callback when the hamburger icon is tapped. Defaults to opening the scaffold drawer.
  final VoidCallback? onMenuTap;

  /// Whether to display a back button instead of the hamburger menu.
  final bool showBackButton;

  /// Callback when the back button is tapped. Defaults to [Navigator.of(context).maybePop()].
  final VoidCallback? onBackTap;

  /// Optional trailing action widget placed to the right of the hamburger row.
  final Widget? trailing;

  const ProgressSectionHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.onMenuTap,
    this.showBackButton = false,
    this.onBackTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Action Row (Back or Hamburger Menu & optional trailing)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (showBackButton)
                Semantics(
                  button: true,
                  label: 'Back',
                  child: GestureDetector(
                    onTap: onBackTap ?? () => Navigator.of(context).maybePop(),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.12),
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.arrow_back_rounded,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                    ),
                  ),
                )
              else
                Semantics(
                  button: true,
                  label: 'Open navigation menu',
                  child: GestureDetector(
                    onTap: onMenuTap ?? () => Scaffold.of(context).openDrawer(),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.12),
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.menu_rounded,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                    ),
                  ),
                ),
              ?trailing,
            ],
          ),

          const SizedBox(height: AppSpacing.md),

          // Title & Subtitle
          Text(
            title,
            style: GoogleFonts.playfairDisplay(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
              height: 1.15,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: GoogleFonts.inter(
              fontSize: 13.5,
              fontWeight: FontWeight.w400,
              color: AppColors.textSecondary.withValues(alpha: 0.9),
              height: 1.35,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
        ],
      ),
    );
  }
}
