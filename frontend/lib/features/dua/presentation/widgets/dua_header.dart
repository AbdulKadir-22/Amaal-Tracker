import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../constants/assets/image_assets.dart';
import '../../../home/presentation/widgets/home_background.dart';

class DuaHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final bool showBackButton;
  final Widget? leading;
  final List<Widget>? actions;
  final Widget? child;
  /// Background mode — mirrors the app-wide HomeBackgroundMode (default / ramadan / menstrual).
  final HomeBackgroundMode mode;

  const DuaHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.showBackButton = false,
    this.leading,
    this.actions,
    this.child,
    this.mode = HomeBackgroundMode.defaultMode,
  });

  @override
  Widget build(BuildContext context) {
    final String bgAsset = switch (mode) {
      HomeBackgroundMode.ramadan => ImageAssets.ramadanBg,
      HomeBackgroundMode.menstrual => ImageAssets.menstrualBg,
      HomeBackgroundMode.defaultMode => ImageAssets.mainBg,
    };

    return Container(
      color: AppColors.primaryDark,
      child: Stack(
        children: [
          // ── Background image (mode-aware) ──
          Positioned.fill(
            child: Image.asset(
              bgAsset,
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
              errorBuilder: (context, error, stackTrace) => Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.darkBackground,
                      AppColors.primaryMedium,
                      AppColors.primaryLight,
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
            ),
          ),

          // ── Darkening overlay gradient for legibility ──
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.black.withValues(alpha: 0.3),
                    AppColors.primaryDark.withValues(alpha: 0.7),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ),

          // ── Main Header Content ──
          SafeArea(
            bottom: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Action Bar (Back / leading, Title / Subtitle, Actions)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (leading != null)
                        Padding(
                          padding: const EdgeInsets.only(right: 12.0, top: 4.0),
                          child: leading!,
                        )
                      else if (showBackButton)
                        Padding(
                          padding: const EdgeInsets.only(right: 12.0, top: 4.0),
                          child: InkWell(
                            onTap: () => Navigator.of(context).maybePop(),
                            borderRadius: BorderRadius.circular(20),
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.15),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.25),
                                ),
                              ),
                              child: const Icon(
                                Icons.arrow_back_rounded,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                          ),
                        ),

                      // Title & Subtitle
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              title,
                              style: GoogleFonts.playfairDisplay(
                                fontSize: 24,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                                letterSpacing: 0.2,
                              ),
                            ),
                            if (subtitle != null) ...[
                              const SizedBox(height: 4),
                              Text(
                                subtitle!,
                                style: GoogleFonts.inter(
                                  fontSize: 12.5,
                                  height: 1.35,
                                  color: const Color(0xFFD1FAE5),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),

                      // Top Right Actions
                      if (actions != null && actions!.isNotEmpty) ...[
                        const SizedBox(width: 8),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: actions!,
                        ),
                      ],
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Optional slotted child (e.g. search bar, filter row)
                // ignore: use_null_aware_elements
                if (child != null) child!,
              ],
            ),
          ),
        ],
      ),
    );
  }
}
