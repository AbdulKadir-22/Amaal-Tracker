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
import '../../../../core/widgets/auth_back_button.dart';
import '../../../../core/widgets/language_selector_button.dart';
import '../../../../core/widgets/social_login_buttons.dart';
import '../../../../core/widgets/unverified_account_modal.dart';
import '../providers/auth_state_provider.dart';

class SignupScreen extends ConsumerStatefulWidget {
  const SignupScreen({super.key});

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _handleSignUp() async {
    if (!_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();
    final userEmail = _emailController.text.trim();
    final success = await ref.read(authStateNotifierProvider.notifier).signUp(
          name: _nameController.text,
          email: userEmail,
          password: _passwordController.text,
          confirmPassword: _confirmPasswordController.text,
        );

    if (mounted) {
      if (success) {
        context.push(RouteNames.verifyEmailPath, extra: userEmail);
      } else {
        final authState = ref.read(authStateNotifierProvider);
        if (authState is AuthError &&
            (authState.message.toLowerCase().contains('unverified') ||
                authState.message.toLowerCase().contains('not verified') ||
                authState.message.toLowerCase().contains('already exists') ||
                authState.message.toLowerCase().contains('verify your email'))) {
          UnverifiedAccountModal.show(context, userEmail);
        }
      }
    }
  }

  void _handleGoogleLogin() async {
    FocusScope.of(context).unfocus();
    final success = await ref
        .read(authStateNotifierProvider.notifier)
        .loginWithGoogle();

    if (mounted && success) {
      final prefService = ref.read(preferenceServiceProvider);
      final authState = ref.read(authStateNotifierProvider);
      if (authState is AuthAuthenticated) {
        final gender = authState.user.gender;
        final hasSelectedGender = prefService.getHasExplicitlySelectedGender();
        if (gender == null || !hasSelectedGender) {
          context.go(RouteNames.chooseGenderPath);
          return;
        }
      }

      final hasCompletedOnboarding =
          prefService.getPermissionOnboardingCompleted();
      if (!hasCompletedOnboarding) {
        context.go(RouteNames.permissionOnboardingPath);
        return;
      }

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
                          AuthBackButton(
                            isRtl: currentLanguage.isRtl,
                            onPressed: () {
                              if (context.canPop()) {
                                context.pop();
                              } else {
                                context.go(RouteNames.welcomePath);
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

                      // Create your account Title
                      Text(
                        localized.createYourAccount,
                        style: AppTypography.headlineMedium.copyWith(
                          fontSize: 28,
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        localized.signUpSubTitle,
                        style: AppTypography.bodyMedium.copyWith(
                          color: AppColors.textMuted,
                          fontSize: 13.5,
                        ),
                        textAlign: TextAlign.center,
                      ),

                      const SizedBox(height: 20),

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
                          children: [
                            // Top Avatar Emblem inside circle
                            _buildAvatarHeader(),

                            const SizedBox(height: 16),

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

                            // Field 1: Name
                            AppTextField(
                              label: localized.nameLabel,
                              hintText: localized.nameHint,
                              controller: _nameController,
                              prefixIcon: Icons.person_outline_rounded,
                              textInputAction: TextInputAction.next,
                              validator: (val) {
                                if (val == null || val.trim().isEmpty) {
                                  return localized.nameRequired;
                                }
                                return null;
                              },
                            ),

                            const SizedBox(height: 14),

                            // Field 2: Email Address
                            AppTextField(
                              label: localized.emailLabel,
                              hintText: localized.emailHint,
                              controller: _emailController,
                              prefixIcon: Icons.mail_outline_rounded,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                              validator: (val) {
                                if (val == null || val.trim().isEmpty || !val.contains('@')) {
                                  return localized.invalidEmail;
                                }
                                return null;
                              },
                            ),

                            const SizedBox(height: 14),

                            // Field 3: Password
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
                              textInputAction: TextInputAction.next,
                              validator: (val) {
                                if (val == null || val.length < 6) {
                                  return localized.invalidPassword;
                                }
                                return null;
                              },
                            ),

                            const SizedBox(height: 14),

                            // Field 4: Confirm Password
                            AppTextField(
                              label: localized.confirmPasswordLabel,
                              hintText: localized.confirmPasswordHint,
                              controller: _confirmPasswordController,
                              isPassword: true,
                              obscureText: _obscureConfirmPassword,
                              onToggleObscure: () {
                                setState(() {
                                  _obscureConfirmPassword = !_obscureConfirmPassword;
                                });
                              },
                              prefixIcon: Icons.lock_outline_rounded,
                              textInputAction: TextInputAction.done,
                              validator: (val) {
                                if (val != _passwordController.text) {
                                  return localized.passwordMismatch;
                                }
                                return null;
                              },
                            ),

                            const SizedBox(height: 20),

                            // Submit Button: Create Account
                            AppButton.primary(
                              text: localized.createAccountButton,
                              icon: Icons.arrow_forward_rounded,
                              isLoading: isLoading,
                              onPressed: _handleSignUp,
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
                              variant: SocialButtonVariant.filledLight,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Bottom Link: Already have an account? Login
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            localized.alreadyHaveAccountLink,
                            style: const TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(width: 6),
                          GestureDetector(
                            onTap: () => context.push(RouteNames.loginPath),
                            child: Text(
                              localized.loginLink,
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

  Widget _buildAvatarHeader() {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0x5502291B),
            border: Border.all(color: const Color(0x4426B079), width: 1.5),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF26B079).withValues(alpha: 0.2),
                blurRadius: 16,
              ),
            ],
          ),
          child: const Icon(
            Icons.person_outline_rounded,
            size: 34,
            color: Color(0xFF26B079),
          ),
        ),
        Positioned(
          top: 6,
          left: 10,
          child: Icon(
            Icons.auto_awesome,
            size: 12,
            color: const Color(0xFF26B079).withValues(alpha: 0.6),
          ),
        ),
        Positioned(
          bottom: 6,
          right: 10,
          child: Icon(
            Icons.auto_awesome,
            size: 12,
            color: const Color(0xFF26B079).withValues(alpha: 0.6),
          ),
        ),
      ],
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
}
