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

  const HomeBackground({
    super.key,
    required this.mode,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final String bgAsset;
    final Color overlayColor;

    switch (mode) {
      case HomeBackgroundMode.ramadan:
        bgAsset = ImageAssets.ramadanBg;
        overlayColor = const Color(0xFFFAF3E6); // Warm golden cream for Ramadan Mode
        break;

      case HomeBackgroundMode.menstrual:
        bgAsset = ImageAssets.menstrualBg;
        overlayColor = const Color(0xFFF6F0FA); // Soft lavender purple for Menstrual Mode
        break;

      case HomeBackgroundMode.defaultMode:
        bgAsset = ImageAssets.mainBg;
        overlayColor = const Color(0xFFF2F6F4); // Soft emerald-tinted light bg for Default Mode
        break;
    }

    final screenHeight = MediaQuery.of(context).size.height;
    // final topBgHeight = screenHeight * 0.28;

    final double topBgHeight = screenHeight *
    (mode == HomeBackgroundMode.defaultMode ? 0.26 : 0.28);

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Stack(
        children: [
          // ---------------------------------------------------------
          // Background layer: top image + bottom overlay extending full scroll length
          // ---------------------------------------------------------
          Positioned.fill(
            child: Column(
              children: [
                // Top background image (scrolls up with header)
                SizedBox(
                  height: topBgHeight,
                  width: double.infinity,
                  child: Image.asset(
                    bgAsset,
                    fit: BoxFit.cover,
                    alignment: Alignment.topCenter,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(color: _fallbackColor(mode));
                    },
                  ),
                ),

                // Bottom overlay extending down to the very end of scroll content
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
          // Scrollable Content
          // ---------------------------------------------------------
          child,
        ],
      ),
    );
  }

  Color _fallbackColor(HomeBackgroundMode mode) {
    switch (mode) {
      case HomeBackgroundMode.ramadan:
        return RamadanColors.background;

      case HomeBackgroundMode.menstrual:
        return MenstrualColors.menstrualBackground;

      case HomeBackgroundMode.defaultMode:
        return const Color(0xFFF7F7F5);
    }
  }
}

enum HomeBackgroundMode {
  defaultMode,
  ramadan,
  menstrual,
}
