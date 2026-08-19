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
import '../../../../core/widgets/auth_back_button.dart';
import '../../../../core/widgets/countdown_timer_text.dart';
import '../../../../core/widgets/language_selector_button.dart';
import '../../../../core/widgets/security_info_card.dart';
import '../../../../core/widgets/verification_code_field.dart';
import '../providers/auth_state_provider.dart';

class EmailVerificationScreen extends ConsumerStatefulWidget {
  final String email;
  final bool isPasswordReset;

  const EmailVerificationScreen({
    super.key,
    this.email = 'abdulkadir@example.com',
    this.isPasswordReset = false,
  });

  @override
  ConsumerState<EmailVerificationScreen> createState() =>
      _EmailVerificationScreenState();
}

class _EmailVerificationScreenState
    extends ConsumerState<EmailVerificationScreen> {
  String _enteredCode = '';
  String? _fieldError;
  bool _canResend = false;
  final GlobalKey<CountdownTimerTextState> _timerKey = GlobalKey();

  void _onVerify() async {
    FocusScope.of(context).unfocus();

    if (_enteredCode.length != 6) {
      final currentLanguage = ref.read(languageProvider);
      final localized = LocalizedStrings.of(currentLanguage);
      setState(() {
        _fieldError = localized.codeMustBe6Digits;
      });
      return;
    }

    setState(() {
      _fieldError = null;
    });

    final success = await ref
        .read(authStateNotifierProvider.notifier)
        .verifyEmail(
          email: widget.email,
          code: _enteredCode,
          isPasswordReset: widget.isPasswordReset,
        );

    if (mounted && success) {
      if (widget.isPasswordReset) {
        context.push(RouteNames.resetPasswordPath, extra: widget.email);
      } else {
        context.go(RouteNames.chooseGenderPath);
      }
    }
  }

  void _onResendCode() async {
    final currentLanguage = ref.read(languageProvider);
    final localized = LocalizedStrings.of(currentLanguage);

    FocusScope.of(context).unfocus();
    final success = await ref
        .read(authStateNotifierProvider.notifier)
        .resendVerificationCode(email: widget.email);

    if (mounted && success) {
      setState(() {
        _canResend = false;
        _fieldError = null;
      });
      _timerKey.currentState?.resetTimer(45);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(localized.verificationCodeResent),
          backgroundColor: AppColors.primaryMedium,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentLanguage = ref.watch(languageProvider);
    final localized = LocalizedStrings.of(currentLanguage);
    final authState = ref.watch(authStateNotifierProvider);
    final isLoading = authState is AuthLoading;

    return Scaffold(
      backgroundColor: AppColors.primaryDark,
      body: Directionality(
        textDirection:
            currentLanguage.isRtl ? TextDirection.rtl : TextDirection.ltr,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // 1. Auth Background Image
            Positioned.fill(
              child: Image.asset(
                ImageAssets.authBg,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    Container(color: AppColors.primaryDark),
              ),
            ),

            // 2. Dark Overlay Gradient
            Positioned.fill(
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xBB011C13),
                      Color(0xEE02291B),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
            ),

            // 3. Main Form Content
            SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                    horizontal: 20.0, vertical: 12.0),
                child: Column(
                  children: [
                    // Top Bar: Back Button (to Signup) & Language Selector
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        AuthBackButton(
                          isRtl: currentLanguage.isRtl,
                          onPressed: () {
                            if (context.canPop()) {
                              context.pop();
                            } else if (widget.isPasswordReset) {
                              context.go(RouteNames.forgotPasswordPath);
                            } else {
                              context.go(RouteNames.signupPath);
                            }
                          },
                        ),
                        const LanguageSelectorButton(),
                      ],
                    ),

                    const SizedBox(height: 12),

                    // Header Logo Emblem
                    _buildLogoEmblem(),

                    const SizedBox(height: 16),

                    // Title: Verify your Email
                    Text(
                      localized.verifyYourEmail,
                      style: AppTypography.headlineMedium.copyWith(
                        fontSize: 28,
                        fontWeight: FontWeight.w600,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 6),

                    // Subtitle: We have sent a 6-digit verification code to
                    Text(
                      localized.verificationCodeSentTo,
                      style: AppTypography.bodyMedium.copyWith(
                        color: AppColors.textMuted,
                        fontSize: 13.5,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 4),

                    // Display User's Email Address in Gold
                    Text(
                      widget.email,
                      style: const TextStyle(
                        color: AppColors.accentGold,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.3,
                      ),
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 24),

                    // Auth Form Card Container
                    Container(
                      padding: const EdgeInsets.all(20.0),
                      decoration: BoxDecoration(
                        color: const Color(0x55043322),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: const Color(0x33E5C158)),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x33000000),
                            blurRadius: 16,
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // Error Message Banner (if AuthState error)
                          if (authState is AuthError) ...[
                            Container(
                              padding: const EdgeInsets.all(12),
                              margin: const EdgeInsets.only(bottom: 16),
                              decoration: BoxDecoration(
                                color: const Color(0x33FF6B6B),
                                borderRadius: BorderRadius.circular(12),
                                border:
                                    Border.all(color: const Color(0x88FF6B6B)),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.error_outline_rounded,
                                      color: Color(0xFFFF6B6B), size: 20),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      authState.message,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12.5,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],

                          // Card Title: Enter the 6-digit code
                          Text(
                            localized.enterDigitCode,
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.3,
                            ),
                            textAlign: TextAlign.center,
                          ),

                          const SizedBox(height: 20),

                          // 6-digit OTP Code Field Widget
                          VerificationCodeField(
                            length: 6,
                            errorText: _fieldError,
                            onChanged: (code) {
                              setState(() {
                                _enteredCode = code;
                                if (_fieldError != null) _fieldError = null;
                              });
                            },
                            onCompleted: (code) {
                              setState(() {
                                _enteredCode = code;
                                _fieldError = null;
                              });
                              _onVerify();
                            },
                          ),

                          const SizedBox(height: 20),

                          // Resend Timer Widget
                          CountdownTimerText(
                            key: _timerKey,
                            initialSeconds: 45,
                            labelPrefix: localized.resendCodeIn,
                            onTimerComplete: () {
                              setState(() {
                                _canResend = true;
                              });
                            },
                          ),

                          const SizedBox(height: 24),

                          // Verify & Continue Button
                          AppButton.primary(
                            text: localized.verifyAndContinue,
                            icon: Icons.arrow_forward_rounded,
                            isLoading: isLoading,
                            onPressed: _onVerify,
                          ),

                          const SizedBox(height: 20),

                          // OR Divider
                          _buildOrDivider(localized.orDivider),

                          const SizedBox(height: 20),

                          // Didn't receive email? Resend Code Button
                          _buildResendEmailButton(localized, isLoading),

                          const SizedBox(height: 20),

                          // Reusable Security Info Card
                          SecurityInfoCard(localized: localized),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLogoEmblem() {
    return Container(
      width: 100,
      height: 100,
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
      ),
    );
  }

  Widget _buildOrDivider(String text) {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 1,
            color: Colors.white12,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Text(
            text,
            style: const TextStyle(
              color: AppColors.textMuted,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.0,
            ),
          ),
        ),
        Expanded(
          child: Container(
            height: 1,
            color: Colors.white12,
          ),
        ),
      ],
    );
  }

  Widget _buildResendEmailButton(LocalizedStrings localized, bool isLoading) {
    final bool isButtonEnabled = _canResend && !isLoading;

    return InkWell(
      onTap: isButtonEnabled ? _onResendCode : null,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
        decoration: BoxDecoration(
          color: const Color(0x3302291B),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isButtonEnabled
                ? const Color(0x99E5C158)
                : const Color(0x33E5C158),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.chat_bubble_outline_rounded,
              size: 18,
              color: isButtonEnabled
                  ? AppColors.textPrimary
                  : AppColors.textMuted,
            ),
            const SizedBox(width: 8),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: '${localized.didntReceiveEmail} ',
                        style: TextStyle(
                          color: isButtonEnabled
                              ? AppColors.textPrimary
                              : AppColors.textMuted,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      TextSpan(
                        text: localized.resendCode,
                        style: TextStyle(
                          color: isButtonEnabled
                              ? AppColors.accentGold
                              : AppColors.textMuted,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
