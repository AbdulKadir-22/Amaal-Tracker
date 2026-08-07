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
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/language_selector_button.dart';
import '../../../../core/widgets/social_login_buttons.dart';
import '../providers/auth_state_provider.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();
    final success = await ref.read(authStateNotifierProvider.notifier).login(
          emailOrPhone: _emailController.text,
          password: _passwordController.text,
        );

    if (mounted && success) {
      context.go(RouteNames.homePath);
    }
  }

  void _handleGoogleLogin() async {
    FocusScope.of(context).unfocus();
    final success = await ref
        .read(authStateNotifierProvider.notifier)
        .loginWithGoogle();

    if (mounted && success) {
      context.go(RouteNames.homePath);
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
        textDirection: currentLanguage.isRtl ? TextDirection.rtl : TextDirection.ltr,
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
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
                child: Form(
                  key: _formKey,
                  child: Column(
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
                                context.go(RouteNames.welcomePath);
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

                      const SizedBox(height: 12),

                      // Header Logo Emblem
                      _buildLogoEmblem(),

                      const SizedBox(height: 16),

                      // Welcome Back Title
                      Text(
                        localized.welcomeBack,
                        style: AppTypography.headlineMedium.copyWith(
                          fontSize: 28,
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        localized.loginSubTitle,
                        style: AppTypography.bodyMedium.copyWith(
                          color: AppColors.textMuted,
                          fontSize: 13.5,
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
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Error Message Banner (if any)
                            if (authState is AuthError) ...[
                              Container(
                                padding: const EdgeInsets.all(12),
                                margin: const EdgeInsets.only(bottom: 16),
                                decoration: BoxDecoration(
                                  color: const Color(0x33FF6B6B),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: const Color(0x88FF6B6B)),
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

                            // Field 1: Email or Phone Number
                            AppTextField(
                              label: localized.emailOrPhoneLabel,
                              hintText: localized.emailOrPhoneHint,
                              controller: _emailController,
                              prefixIcon: Icons.person_outline_rounded,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                              validator: (val) {
                                if (val == null || val.trim().isEmpty) {
                                  return localized.invalidEmailOrPhone;
                                }
                                return null;
                              },
                            ),

                            const SizedBox(height: 16),

                            // Field 2: Password
                            AppTextField(
                              label: localized.passwordLabel,
                              hintText: localized.passwordHint,
                              controller: _passwordController,
                              isPassword: true,
                              obscureText: _obscurePassword,
                              onToggleObscure: () {
                                setState(() {
                                  _obscurePassword = !_obscurePassword;
                                });
                              },
                              prefixIcon: Icons.lock_outline_rounded,
                              textInputAction: TextInputAction.done,
                              validator: (val) {
                                if (val == null || val.length < 6) {
                                  return localized.invalidPassword;
                                }
                                return null;
                              },
                            ),

                            // Forgot Password Link
                            Align(
                              alignment: currentLanguage.isRtl
                                  ? Alignment.centerLeft
                                  : Alignment.centerRight,
                              child: TextButton(
                                onPressed: () =>
                                    context.push(RouteNames.forgotPasswordPath),
                                style: TextButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 8,
                                    horizontal: 4,
                                  ),
                                ),
                                child: Text(
                                  localized.forgotPassword,
                                  style: const TextStyle(
                                    color: AppColors.accentGold,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(height: 12),

                            // Login Submit Button
                            AppButton.primary(
                              text: localized.loginButton,
                              icon: Icons.arrow_forward_rounded,
                              isLoading: isLoading,
                              onPressed: _handleLogin,
                            ),

                            const SizedBox(height: 20),

                            // OR Divider
                            _buildOrDivider(localized.orDivider),

                            const SizedBox(height: 20),

                            // Social Login Button (Google)
                            SocialLoginButton.google(
                              title: localized.continueWithGoogle,
                              isLoading: isLoading,
                              onPressed: _handleGoogleLogin,
                              variant: SocialButtonVariant.outlineDark,
                            ),

                            const SizedBox(height: 20),

                            // Privacy Security Notice Box
                            _buildPrivacyBox(localized),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Bottom Link: Don't have an account? Sign Up
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            localized.dontHaveAccount,
                            style: const TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(width: 6),
                          GestureDetector(
                            onTap: () => context.push(RouteNames.signupPath),
                            child: Text(
                              localized.signUp,
                              style: const TextStyle(
                                color: AppColors.accentGold,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),
                    ],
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

  Widget _buildPrivacyBox(LocalizedStrings localized) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0x22011C13),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0x33109B67)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0x33109B67),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.shield_outlined,
              color: Color(0xFF26B079),
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  localized.privacyBoxTitle,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  localized.privacyBoxSub,
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
