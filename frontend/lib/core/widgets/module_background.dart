import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';
import '../../constants/assets/image_assets.dart';
import '../../features/home/presentation/widgets/home_background.dart'; // For HomeBackgroundMode

class ModuleBackground extends StatelessWidget {
  final HomeBackgroundMode mode;
  final Widget headerContent;
  final Widget bodyContent;

  const ModuleBackground({
    super.key,
    this.mode = HomeBackgroundMode.defaultMode,
    required this.headerContent,
    required this.bodyContent,
  });

  @override
  Widget build(BuildContext context) {
    final String bgAsset = switch (mode) {
      HomeBackgroundMode.ramadan => ImageAssets.ramadanBg,
      HomeBackgroundMode.menstrual => ImageAssets.menstrualBg,
      HomeBackgroundMode.defaultMode => ImageAssets.mainBg,
    };

    final Color sheetColor = switch (mode) {
      HomeBackgroundMode.ramadan => AppColors.homeBackgroundRamadan,
      HomeBackgroundMode.menstrual => AppColors.homeBackgroundMenstrual,
      HomeBackgroundMode.defaultMode => RamadanColors.background,
    };

    return Column(
      children: [
        // ── Header Section with Background Image ──
        Container(
          color: AppColors.primaryDark,
          child: Stack(
            children: [
              // Background image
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
              // Header content
              SafeArea(
                bottom: false,
                child: headerContent,
              ),
            ],
          ),
        ),

        // ── Scrollable Body Section ──
        Expanded(
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: sheetColor,
            ),
            child: bodyContent,
          ),
        ),
      ],
    );
  }
}