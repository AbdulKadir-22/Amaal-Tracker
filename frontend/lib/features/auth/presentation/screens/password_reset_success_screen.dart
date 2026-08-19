import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/di/providers.dart';
import '../../../../app/localization/app_strings_localized.dart';
import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../constants/assets/icon_assets.dart';
import '../../../../constants/assets/image_assets.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/contact_support_footer.dart';
import '../../../../core/widgets/language_selector_button.dart';
import '../../../../core/widgets/security_info_card.dart';

class PasswordResetSuccessScreen extends ConsumerWidget {
  const PasswordResetSuccessScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentLanguage = ref.watch(languageProvider);
    final localized = LocalizedStrings.of(currentLanguage);

    return Scaffold(
      backgroundColor: AppColors.primaryDark,
      body: Directionality(
        textDirection: currentLanguage.isRtl ? TextDirection.rtl : TextDirection.ltr,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Background Image
            Positioned.fill(
              child: Image.asset(
                ImageAssets.authBg,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    Container(color: AppColors.primaryDark),
              ),
            ),

            // Gradient Overlay
            Positioned.fill(
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xCC011C13),
                      Color(0xF202291B),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
            ),

            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 480),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Top Bar: Language Selector
                        Align(
                          alignment: currentLanguage.isRtl
                              ? Alignment.centerLeft
                              : Alignment.centerRight,
                          child: const LanguageSelectorButton(),
                        ),

                        const SizedBox(height: 16),

                        // Logo Emblem Header
                        _buildLogoEmblem(),

                        const SizedBox(height: 24),

                        // Success Icon / Illustration Badge
                        _buildSuccessBadge(),

                        const SizedBox(height: 24),

                        // Title & Subtitle
                        Center(
                          child: Column(
                            children: [
                              Text(
                                localized.passwordResetSuccessTitle,
                                style: AppTypography.headlineMedium.copyWith(
                                  fontSize: 26,
                                  fontWeight: FontWeight.bold,
                                  height: 1.25,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 12),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                                child: Text(
                                  localized.passwordResetSuccessSub,
                                  textAlign: TextAlign.center,
                                  style: AppTypography.bodyMedium.copyWith(
                                    color: AppColors.textMuted,
                                    fontSize: 14,
                                    height: 1.4,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 28),

                        // Security Info Card
                        SecurityInfoCard(
                          localized: localized,
                          title: localized.accountIsSecureTitle,
                          subtitle: localized.loginWithNewPasswordSub,
                        ),

                        const SizedBox(height: 24),

                        // Primary Button: Go to Login
                        AppButton.primary(
                          text: localized.goToLogin,
                          icon: Icons.arrow_forward_rounded,
                          onPressed: () {
                            context.go(RouteNames.loginPath);
                          },
                        ),

                        const SizedBox(height: 14),

                        // Secondary Button: Back to Home
                        AppButton.secondary(
                          text: localized.backToHome,
                          icon: Icons.home_outlined,
                          isIconLeading: true,
                          onPressed: () {
                            context.go(RouteNames.welcomePath);
                          },
                        ),

                        const SizedBox(height: 24),

                        // Contact Support Footer
                        ContactSupportFooter(localized: localized),

                        const SizedBox(height: 12),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLogoEmblem() {
    return Center(
      child: Container(
        width: 80,
        height: 80,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: AppColors.goldGlow.withValues(alpha: 0.16),
              blurRadius: 24,
            ),
          ],
        ),
        child: Image.asset(
          IconAssets.appIconForeground,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
        ),
      ),
    );
  }

  Widget _buildSuccessBadge() {
    return Center(
      child: Container(
        width: 110,
        height: 110,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0x664ADE80), width: 2),
          boxShadow: const [
            BoxShadow(
              color: Color(0x3326B079),
              blurRadius: 32,
              spreadRadius: 4,
            ),
          ],
        ),
        child: Center(
          child: Container(
            width: 86,
            height: 86,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0x33043322),
              border: Border.all(color: const Color(0xFF26B079), width: 1.5),
            ),
            child: const Icon(
              Icons.check_rounded,
              size: 48,
              color: Color(0xFF4ADE80),
            ),
          ),
        ),
      ),
    );
  }
}
