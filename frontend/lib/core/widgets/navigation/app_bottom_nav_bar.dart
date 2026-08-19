import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/di/providers.dart';
import '../../../app/localization/app_strings_localized.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../constants/assets/icon_assets.dart';

/// Pure presentation widget for bottom navigation matching the Amaal Tracker design.
///
/// Features 5 tabs: Home, Namaz, Dua, Progress, Profile.
/// Floating pill-shaped dark container with an active lifted circular icon badge
/// in accent green and a small white indicator dot.
class AppBottomNavBar extends ConsumerWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  // Named Layout & Animation Constants (No Magic Numbers)
  static const double navBarTotalHeight = 76.0;
  static const double pillBarHeight = 60.0;
  static const double pillCornerRadius = 32.0;
  static const double horizontalMargin = AppSpacing.md;
  static const double bottomMargin = AppSpacing.md;
  static const double itemSpacing = AppSpacing.xs;

  static const double activeBadgeSize = 44.0;
  static const double iconSize = 22.0;
  static const double activeIconScale = 1.15;
  static const double activeLiftOffset = -12.0;
  static const double indicatorDotSize = 4.0;

  static const Duration animDuration = Duration(milliseconds: 180);
  static const Curve animCurve = Curves.easeOutCubic;

  const AppBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentLanguage = ref.watch(languageProvider);
    final localized = LocalizedStrings.of(currentLanguage);

    final items = [
      _NavItemData(
        label: localized.navHome,
        activeIcon: IconAssets.navHomeActive,
        inactiveIcon: IconAssets.navHomeInactive,
      ),
      _NavItemData(
        label: localized.navNamaz,
        activeIcon: IconAssets.navNamazActive,
        inactiveIcon: IconAssets.navNamazInactive,
      ),
      _NavItemData(
        label: localized.navDua,
        activeIcon: IconAssets.navDuaActive,
        inactiveIcon: IconAssets.navDuaInactive,
      ),
      _NavItemData(
        label: localized.navProgress,
        activeIcon: IconAssets.navProgressActive,
        inactiveIcon: IconAssets.navProgressInactive,
      ),
      _NavItemData(
        label: localized.navProfile,
        activeIcon: IconAssets.navProfileActive,
        inactiveIcon: IconAssets.navProfileInactive,
      ),
    ];

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.only(
          left: horizontalMargin,
          right: horizontalMargin,
          bottom: bottomMargin,
        ),
        child: SizedBox(
          height: navBarTotalHeight,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.bottomCenter,
            children: [
              // ── 1. Floating Pill Background ──
              Container(
                height: pillBarHeight,
                decoration: BoxDecoration(
                  color: AppColors.navBarBackground,
                  borderRadius: BorderRadius.circular(pillCornerRadius),
                  border: Border.all(
                    color: AppColors.primaryMedium.withAlpha(80),
                    width: 1.0,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x66000000),
                      blurRadius: 20,
                      offset: Offset(0, 8),
                    ),
                  ],
                ),
              ),

              // ── 2. Navigation Items Row ──
              SizedBox(
                height: navBarTotalHeight,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: List.generate(items.length, (index) {
                    final isActive = index == currentIndex;
                    final item = items[index];

                    return Expanded(
                      child: GestureDetector(
                        onTap: () => onTap(index),
                        behavior: HitTestBehavior.opaque,
                        child: _NavItemWidget(
                          item: item,
                          isActive: isActive,
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItemData {
  final String label;
  final IconData activeIcon;
  final IconData inactiveIcon;

  const _NavItemData({
    required this.label,
    required this.activeIcon,
    required this.inactiveIcon,
  });
}

class _NavItemWidget extends StatelessWidget {
  final _NavItemData item;
  final bool isActive;

  const _NavItemWidget({
    required this.item,
    required this.isActive,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.bottomCenter,
      children: [
        AnimatedPositioned(
          duration: AppBottomNavBar.animDuration,
          curve: AppBottomNavBar.animCurve,
          bottom: isActive ? AppBottomNavBar.activeLiftOffset + 18.0 : 16.0,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // ── Icon / Badge Container ──
              AnimatedContainer(
                duration: AppBottomNavBar.animDuration,
                curve: AppBottomNavBar.animCurve,
                width: isActive
                    ? AppBottomNavBar.activeBadgeSize
                    : AppBottomNavBar.iconSize,
                height: isActive
                    ? AppBottomNavBar.activeBadgeSize
                    : AppBottomNavBar.iconSize,
                decoration: isActive
                    ? BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          colors: [
                            AppColors.navBarActiveBadgeStart,
                            AppColors.navBarActiveBadgeEnd,
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.navBarActiveBadgeStart
                                .withAlpha(120),
                            blurRadius: 12,
                            spreadRadius: 2,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      )
                    : const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.transparent,
                      ),
                child: Center(
                  child: AnimatedScale(
                    duration: AppBottomNavBar.animDuration,
                    curve: AppBottomNavBar.animCurve,
                    scale: isActive ? AppBottomNavBar.activeIconScale : 1.0,
                    child: Icon(
                      isActive ? item.activeIcon : item.inactiveIcon,
                      size: AppBottomNavBar.iconSize,
                      color: isActive
                          ? AppColors.textPrimary
                          : AppColors.navBarInactiveIcon,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: AppBottomNavBar.itemSpacing),

              // ── Label Text ──
              AnimatedDefaultTextStyle(
                duration: AppBottomNavBar.animDuration,
                curve: AppBottomNavBar.animCurve,
                style: isActive
                    ? AppTypography.navLabelActive
                    : AppTypography.navLabel,
                child: Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),

              // ── Small White Indicator Dot below Active Badge / Label ──
              const SizedBox(height: 2.0),
              AnimatedOpacity(
                duration: AppBottomNavBar.animDuration,
                curve: AppBottomNavBar.animCurve,
                opacity: isActive ? 1.0 : 0.0,
                child: Container(
                  width: AppBottomNavBar.indicatorDotSize,
                  height: AppBottomNavBar.indicatorDotSize,
                  decoration: const BoxDecoration(
                    color: AppColors.navBarIndicatorDot,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
