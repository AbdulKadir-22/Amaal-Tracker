import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../constants/assets/image_assets.dart';

/// Reusable scrollable background widget with a mode-specific background image
/// at top (~26% screen height) and bottom overlay extending for the full scrollable height.
///
/// As the page scrolls, the top background image scrolls UP with the header,
/// and the overlay color covers the entire rest of the scrollable content.
class HomeBackground extends StatelessWidget {
  final HomeBackgroundMode mode;
  final Widget child;
  final bool isScrollable;

  const HomeBackground({
    super.key,
    required this.mode,
    required this.child,
    this.isScrollable = true,
  });

  @override
  Widget build(BuildContext context) {
    final String bgAsset;
    final Color overlayColor;

    switch (mode) {
      case HomeBackgroundMode.ramadan:
        bgAsset = ImageAssets.ramadanBg;
        overlayColor = AppColors.homeBackgroundRamadan;
        break;

      case HomeBackgroundMode.menstrual:
        bgAsset = ImageAssets.menstrualBg;
        overlayColor = AppColors.homeBackgroundMenstrual;
        break;

      case HomeBackgroundMode.defaultMode:
        bgAsset = ImageAssets.mainBg;
        overlayColor = AppColors.homeBackgroundDefault;
        break;
    }

    final screenHeight = MediaQuery.of(context).size.height;
    // final topBgHeight = screenHeight * 0.28;

    final double topBgHeight = screenHeight *
        (mode == HomeBackgroundMode.defaultMode ? 0.26 : 0.28);

    final backgroundStack = Stack(
      children: [
        // ---------------------------------------------------------
        // Background layer: top image + bottom overlay extending full height
        // ---------------------------------------------------------
        Positioned.fill(
          child: Column(
            children: [
              // Top background image
              SizedBox(
                height: topBgHeight,
                width: double.infinity,
                child: _buildTopImage(bgAsset, overlayColor),
              ),

              // Bottom overlay
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: overlayColor,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(0),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        // ---------------------------------------------------------
        // Content
        // ---------------------------------------------------------
        child,
      ],
    );

    if (!isScrollable) {
      return backgroundStack;
    }

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: backgroundStack,
    );
  }

  /// The header image, veiled and faded into [overlayColor] in default mode.
  ///
  /// The default-mode image is dark, while its text is dark emerald on a light
  /// background, so the veil keeps the greeting legible and blends the image
  /// into the page instead of ending on a hard edge.
  Widget _buildTopImage(String bgAsset, Color overlayColor) {
    final image = Image.asset(
      bgAsset,
      fit: BoxFit.cover,
      alignment: Alignment.topCenter,
      errorBuilder: (context, error, stackTrace) {
        return Container(color: _fallbackColor(mode));
      },
    );

    if (mode != HomeBackgroundMode.defaultMode) return image;

    return Stack(
      fit: StackFit.expand,
      children: [
        image,
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [AppColors.homeHeaderScrim, overlayColor],
            ),
          ),
        ),
      ],
    );
  }

  Color _fallbackColor(HomeBackgroundMode mode) {
    switch (mode) {
      case HomeBackgroundMode.ramadan:
        return RamadanColors.background;

      case HomeBackgroundMode.menstrual:
        return MenstrualColors.menstrualBackground;

      case HomeBackgroundMode.defaultMode:
        return AppColors.homeBackgroundFallback;
    }
  }
}

enum HomeBackgroundMode {
  defaultMode,
  ramadan,
  menstrual,
}
