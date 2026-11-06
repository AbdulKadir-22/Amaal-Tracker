import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/di/providers.dart';
import '../../../../app/localization/app_strings_localized.dart';
import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../constants/app_constants.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/language_selector_button.dart';
import '../widgets/guest_name_modal.dart';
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
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isShort = constraints.maxHeight < 700;

                  return SingleChildScrollView(
                    physics: const ClampingScrollPhysics(),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: IntrinsicHeight(
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 20.0,
                            vertical: isShort ? 6.0 : 10.0,
                          ),
                          child: Column(
                            children: [
                              // Top Bar - Language Selector Button
                              Align(
                                alignment: currentLanguage.isRtl
                                    ? Alignment.centerLeft
                                    : Alignment.centerRight,
                                child: const LanguageSelectorButton(),
                              ),

                              SizedBox(height: isShort ? 6 : 10),

                              // Logo Emblem
                              _buildLogoEmblem(screenSize, isShort: isShort),

                              SizedBox(height: isShort ? 6 : 10),

                              // Brand Name: Amaal TRACKER
                              Text(
                                AppStrings.amaal,
                                style: AppTypography.brandAmaal.copyWith(
                                  fontSize: isShort ? 34 : 40,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 2),
                              Padding(
                                padding: const EdgeInsets.only(left: 6.0),
                                child: Text(
                                  AppStrings.tracker,
                                  style: AppTypography.brandTracker.copyWith(
                                    fontSize: isShort ? 18 : 22,
                                    letterSpacing: isShort ? 5.0 : 7.0,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),

                              SizedBox(height: isShort ? 6 : 10),

                              // Ornamental Divider
                              _buildOrnamentalDivider(),

                              SizedBox(height: isShort ? 8 : 14),

                              // Welcome Title
                              Text(
                                localized.welcomeTitle,
                                style: AppTypography.headlineMedium.copyWith(
                                  fontSize: isShort ? 24 : 28,
                                  height: 1.15,
                                  fontWeight: FontWeight.w600,
                                ),
                                textAlign: TextAlign.center,
                              ),

                              SizedBox(height: isShort ? 6 : 8),

                              // Subtitle / Description
                              Text(
                                localized.welcomeSubtitle,
                                style: AppTypography.bodyMedium.copyWith(
                                  color: const Color(0xFFDFB243),
                                  fontSize: isShort ? 12.5 : 13.5,
                                  height: 1.3,
                                ),
                                textAlign: TextAlign.center,
                              ),

                              SizedBox(height: isShort ? 6 : 10),

                              const Spacer(),

                              // 3 Feature Pillars Row
                              _buildFeaturePillars(localized, isShort: isShort),

                              const Spacer(),

                              // Action Buttons (Shared AppButton Components)
                              AppButton.primary(
                                text: localized.getStarted,
                                icon: Icons.arrow_forward_rounded,
                                height: isShort ? 48.0 : 52.0,
                                onPressed: () => context.push(RouteNames.signupPath),
                              ),

                              SizedBox(height: isShort ? 8 : 10),

                              AppButton.secondary(
                                text: localized.alreadyHaveAccount,
                                height: isShort ? 48.0 : 52.0,
                                onPressed: () => context.push(RouteNames.loginPath),
                              ),

                              const SizedBox(height: 6),

                              // Skip Signup (Guest Mode) Button
                              TextButton(
                                onPressed: () => GuestNameModal.show(context),
                                style: TextButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 6,
                                    horizontal: 16,
                                  ),
                                ),
                                child: Text(
                                  localized.skipSignup,
                                  style: const TextStyle(
                                    color: AppColors.accentGold,
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 0.3,
                                  ),
                                ),
                              ),

                              SizedBox(height: isShort ? 6 : 8),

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

                              const SizedBox(height: 4),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLogoEmblem(Size screenSize, {bool isShort = false}) {
    final double logoSize = isShort
        ? (screenSize.height * 0.10).clamp(60.0, 85.0)
        : (screenSize.height * 0.12).clamp(75.0, 110.0);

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


  Widget _buildFeaturePillars(LocalizedStrings localized, {bool isShort = false}) {
    return Container(
      padding: EdgeInsets.symmetric(
        vertical: isShort ? 8 : 12,
        horizontal: 8,
      ),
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
