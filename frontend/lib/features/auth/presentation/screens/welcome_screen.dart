import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/di/providers.dart';
import '../../../../app/localization/app_strings_localized.dart';
import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../constants/app_constants.dart';
import '../../../../constants/enums/app_language.dart';
import '../../../../core/widgets/app_button.dart';
import 'splash_screen.dart';

class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentLanguage = ref.watch(languageProvider);
    final localized = LocalizedStrings.of(currentLanguage);
    final screenSize = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: AppColors.primaryDark,
      body: Directionality(
        textDirection: currentLanguage.isRtl ? TextDirection.rtl : TextDirection.ltr,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // 1. Background Image - Same as Splash Screen
            Positioned.fill(
              child: Image.asset(
                ImageAssets.splashBg,
                fit: BoxFit.fill,
                width: double.infinity,
                height: double.infinity,
                errorBuilder: (context, error, stackTrace) => Container(
                  color: AppColors.primaryDark,
                ),
              ),
            ),

            // 2. Dark Overlay Gradient
            Positioned.fill(
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0x77011C13),
                      Color(0x22011C13),
                      Color(0xBB011C13),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: [0.0, 0.45, 1.0],
                  ),
                ),
              ),
            ),

            // 3. Main Content
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
                child: Column(
                  children: [
                    // Top Bar - Language Selector Button
                    Align(
                      alignment: currentLanguage.isRtl
                          ? Alignment.centerLeft
                          : Alignment.centerRight,
                      child: _buildLanguageSelector(context, ref, currentLanguage),
                    ),

                    const SizedBox(height: 12),

                    // Logo Emblem
                    _buildLogoEmblem(screenSize),

                    const SizedBox(height: 12),

                    // Brand Name: Amaal TRACKER
                    Text(
                      AppStrings.amaal,
                      style: AppTypography.brandAmaal.copyWith(fontSize: 42),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 2),
                    Padding(
                      padding: const EdgeInsets.only(left: 6.0),
                      child: Text(
                        AppStrings.tracker,
                        style: AppTypography.brandTracker.copyWith(fontSize: 22, letterSpacing: 7.0),
                        textAlign: TextAlign.center,
                      ),
                    ),

                    const SizedBox(height: 10),

                    // Ornamental Divider
                    _buildOrnamentalDivider(),

                    const SizedBox(height: 16),

                    // Welcome Title
                    Text(
                      localized.welcomeTitle,
                      style: AppTypography.headlineMedium.copyWith(
                        fontSize: 30,
                        height: 1.15,
                        fontWeight: FontWeight.w600,
                      ),
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 10),

                    // Subtitle / Description
                    Text(
                      localized.welcomeSubtitle,
                      style: AppTypography.bodyMedium.copyWith(
                        color: const Color(0xFFDFB243),
                        fontSize: 13.5,
                        height: 1.35,
                      ),
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 10),

                    const Spacer(),

                    // 3 Feature Pillars Row
                    _buildFeaturePillars(localized),

                    const Spacer(),

                    // Action Buttons (Shared AppButton Components)
                    AppButton.primary(
                      text: localized.getStarted,
                      icon: Icons.arrow_forward_rounded,
                      onPressed: () => context.push(RouteNames.signupPath),
                    ),

                    const SizedBox(height: 12),

                    AppButton.secondary(
                      text: localized.alreadyHaveAccount,
                      onPressed: () => context.push(RouteNames.loginPath),
                    ),

                    const SizedBox(height: 14),

                    // Privacy Footer
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.lock_outline_rounded,
                          size: 13,
                          color: AppColors.textMuted,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          localized.privacyNotice,
                          style: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLanguageSelector(
      BuildContext context, WidgetRef ref, AppLanguage currentLanguage) {
    return InkWell(
      onTap: () => _showLanguageBottomSheet(context, ref, currentLanguage),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: const Color(0x55043322),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0x44E5C158), width: 1),
          boxShadow: const [
            BoxShadow(
              color: Color(0x22000000),
              blurRadius: 6,
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.language_rounded,
              size: 16,
              color: AppColors.textSecondary,
            ),
            const SizedBox(width: 6),
            Text(
              currentLanguage.displayName,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(width: 4),
            const Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 18,
              color: AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }

  void _showLanguageBottomSheet(
      BuildContext context, WidgetRef ref, AppLanguage currentLanguage) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF042D1E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Select Language / اختر اللغة',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              ...AppLanguage.values.map((lang) {
                final isSelected = lang == currentLanguage;
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0x33E5C158)
                        : const Color(0x22011C13),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.accentGold
                          : const Color(0x22E5C158),
                    ),
                  ),
                  child: ListTile(
                    leading: Text(lang.flag, style: const TextStyle(fontSize: 22)),
                    title: Text(
                      '${lang.displayName} (${lang.nativeName})',
                      style: TextStyle(
                        color: isSelected
                            ? AppColors.accentGold
                            : AppColors.textPrimary,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                    trailing: isSelected
                        ? const Icon(Icons.check_circle_rounded, color: AppColors.accentGold)
                        : null,
                    onTap: () {
                      ref.read(languageProvider.notifier).state = lang;
                      Navigator.pop(context);
                    },
                  ),
                );
              }),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLogoEmblem(Size screenSize) {
    final double logoSize = (screenSize.height * 0.14).clamp(90.0, 130.0);

    return Container(
      width: logoSize,
      height: logoSize,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: AppColors.goldGlow.withValues(alpha: 0.16),
            blurRadius: 28,
            spreadRadius: 6,
          ),
        ],
      ),
      child: Image.asset(
        IconAssets.appIconForeground,
        fit: BoxFit.contain,
      ),
    );
  }

  Widget _buildOrnamentalDivider() {
    return SizedBox(
      width: 200,
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 1,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.transparent, AppColors.accentGold],
                ),
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 8.0),
            child: IslamicStarIcon(size: 14, color: AppColors.accentGold),
          ),
          Expanded(
            child: Container(
              height: 1,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.accentGold, Colors.transparent],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }


  Widget _buildFeaturePillars(LocalizedStrings localized) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: const Color(0x3302291B),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0x22E5C158)),
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            Expanded(
              child: _buildFeatureItem(
                icon: Icons.mosque_outlined,
                title: localized.feature1Title,
                subtitle: localized.feature1Sub,
              ),
            ),
            Container(width: 1, color: const Color(0x33E5C158)),
            Expanded(
              child: _buildFeatureItem(
                icon: Icons.auto_stories_rounded,
                title: localized.feature2Title,
                subtitle: localized.feature2Sub,
              ),
            ),
            Container(width: 1, color: const Color(0x33E5C158)),
            Expanded(
              child: _buildFeatureItem(
                icon: Icons.trending_up_rounded,
                title: localized.feature3Title,
                subtitle: localized.feature3Sub,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureItem({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0x44043322),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0x33E5C158)),
            ),
            child: Icon(
              icon,
              size: 22,
              color: AppColors.accentGold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(
              color: AppColors.textMuted,
              fontSize: 9.5,
              height: 1.2,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
