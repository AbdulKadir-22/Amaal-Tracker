import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/di/providers.dart';
import '../../../../app/localization/app_strings_localized.dart';
import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../constants/assets/image_assets.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/language_selector_button.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final TextEditingController _emailController = TextEditingController();
  bool _isSubmitted = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentLanguage = ref.watch(languageProvider);
    final localized = LocalizedStrings.of(currentLanguage);

    return Scaffold(
      backgroundColor: AppColors.primaryDark,
      body: Directionality(
        textDirection: currentLanguage.isRtl ? TextDirection.rtl : TextDirection.ltr,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Background Image (auth-bg)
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
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Top Bar: Back Button & Language Selector
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          onPressed: () {
                            if (context.canPop()) {
                              context.pop();
                            } else {
                              context.go(RouteNames.loginPath);
                            }
                          },
                          icon: Icon(
                            currentLanguage.isRtl
                                ? Icons.arrow_forward_ios_rounded
                                : Icons.arrow_back_ios_new_rounded,
                            color: AppColors.textPrimary,
                            size: 18,
                          ),
                          style: IconButton.styleFrom(
                            backgroundColor: const Color(0x3302291B),
                            side: const BorderSide(color: Color(0x33E5C158)),
                          ),
                        ),
                        const LanguageSelectorButton(),
                      ],
                    ),

                    const Spacer(),

                    // Header Icon & Title
                    Center(
                      child: Column(
                        children: [
                          Container(
                            width: 72,
                            height: 72,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: const Color(0x44043322),
                              border: Border.all(color: const Color(0x44E5C158)),
                            ),
                            child: const Icon(
                              Icons.lock_reset_rounded,
                              size: 36,
                              color: AppColors.accentGold,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            localized.forgotPasswordTitle,
                            style: AppTypography.headlineMedium.copyWith(
                              fontSize: 26,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16.0),
                            child: Text(
                              localized.forgotPasswordSub,
                              textAlign: TextAlign.center,
                              style: AppTypography.bodyMedium,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 28),

                    // Card Container
                    Container(
                      padding: const EdgeInsets.all(20.0),
                      decoration: BoxDecoration(
                        color: const Color(0x55043322),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0x33E5C158)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (_isSubmitted) ...[
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: const Color(0x3326B079),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: const Color(0x6626B079)),
                              ),
                              child: const Row(
                                children: [
                                  Icon(Icons.check_circle_outline_rounded,
                                      color: Color(0xFF26B079)),
                                  SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      'Reset instructions sent! Please check your inbox.',
                                      style: TextStyle(
                                        color: AppColors.textPrimary,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                          ] else ...[
                            AppTextField(
                              label: localized.emailOrPhoneLabel,
                              hintText: localized.emailOrPhoneHint,
                              controller: _emailController,
                              prefixIcon: Icons.email_outlined,
                              keyboardType: TextInputType.emailAddress,
                            ),
                            const SizedBox(height: 20),
                          ],

                          AppButton.primary(
                            text: _isSubmitted
                                ? localized.backToLogin
                                : localized.sendResetLink,
                            onPressed: () {
                              if (_isSubmitted) {
                                context.go(RouteNames.loginPath);
                              } else {
                                setState(() {
                                  _isSubmitted = true;
                                });
                              }
                            },
                          ),
                        ],
                      ),
                    ),

                    const Spacer(),

                    // Back to login bottom link
                    Center(
                      child: TextButton(
                        onPressed: () => context.go(RouteNames.loginPath),
                        child: Text(
                          localized.backToLogin,
                          style: const TextStyle(
                            color: AppColors.accentGold,
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
