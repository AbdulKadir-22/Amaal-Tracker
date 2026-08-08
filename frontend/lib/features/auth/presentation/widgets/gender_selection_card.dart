import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../constants/assets/icon_assets.dart';
import '../../../../constants/enums/gender.dart';

class GenderSelectionCard extends StatelessWidget {
  final Gender gender;
  final bool isSelected;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const GenderSelectionCard({
    super.key,
    required this.gender,
    required this.isSelected,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const activeAccentColor = Color(0xFF109B67);
    const activeGlowColor = Color(0x44109B67);
    const inactiveBorderColor = Color(0x33E5C158);
    const avatarGoldColor = Color(0xFFE5C158);

    final svgPath =
        gender == Gender.male ? IconAssets.maleSvg : IconAssets.femaleSvg;

    return Expanded(
      child: Semantics(
        button: true,
        selected: isSelected,
        label: '$title, $subtitle',
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            onTap: isSelected ? null : onTap,
            behavior: HitTestBehavior.opaque,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeInOut,
              height: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 20),
              decoration: BoxDecoration(
                color: isSelected
                    ? const Color(0x55043322)
                    : const Color(0x3302291B),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: isSelected ? activeAccentColor : inactiveBorderColor,
                  width: isSelected ? 2.0 : 1.2,
                ),
                boxShadow: isSelected
                    ? const [
                        BoxShadow(
                          color: activeGlowColor,
                          blurRadius: 16,
                          spreadRadius: 1,
                        ),
                      ]
                    : const [
                        BoxShadow(
                          color: Color(0x22000000),
                          blurRadius: 10,
                        ),
                      ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.max,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Column(
                    children: [
                      // Top-Right Radio Indicator
                      Align(
                        alignment: Alignment.topRight,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 22,
                          height: 22,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isSelected
                                  ? activeAccentColor
                                  : const Color(0x66A0B2A6),
                              width: 2.0,
                            ),
                          ),
                          child: isSelected
                              ? Center(
                                  child: Container(
                                    width: 10,
                                    height: 10,
                                    decoration: const BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: activeAccentColor,
                                    ),
                                  ),
                                )
                              : null,
                        ),
                      ),

                      const SizedBox(height: 8),

                      // Avatar SVG Icon Container
                      Container(
                        width: 90,
                        height: 90,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isSelected
                              ? const Color(0x33109B67)
                              : const Color(0x11E5C158),
                          border: Border.all(
                            color: isSelected
                                ? activeAccentColor.withValues(alpha: 0.5)
                                : avatarGoldColor.withValues(alpha: 0.3),
                            width: 1.5,
                          ),
                        ),
                        child: Center(
                          child: SvgPicture.asset(
                            svgPath,
                            width: 56,
                            height: 56,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  Column(
                    children: [
                      // Title Text
                      Text(
                        title,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.3,
                        ),
                        textAlign: TextAlign.center,
                      ),

                      const SizedBox(height: 6),

                      // Subtitle Description Text (minHeight ensures equal card heights & alignment)
                      ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 34),
                        child: Text(
                          subtitle,
                          style: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                            height: 1.3,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
