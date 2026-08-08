import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/di/providers.dart';
import '../../../../app/localization/app_strings_localized.dart';
import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../constants/assets/image_assets.dart';
import '../../../../core/widgets/auth_back_button.dart';
import '../../../../core/widgets/auth_email_field.dart';
import '../../../../core/widgets/auth_info_card.dart';
import '../../../../core/widgets/auth_primary_button.dart';
import '../../../../core/widgets/language_selector_button.dart';
import '../providers/auth_state_provider.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  String? _emailError;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _handleSubmit() async {
    FocusScope.of(context).unfocus();
    final currentLanguage = ref.read(languageProvider);
    final localized = LocalizedStrings.of(currentLanguage);

    final email = _emailController.text.trim();
    if (email.isEmpty) {
      setState(() {
        _emailError = localized.invalidEmail;
      });
      return;
    }

    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(email)) {
      setState(() {
        _emailError = localized.invalidEmail;
      });
      return;
    }

    setState(() {
      _emailError = null;
    });

    final success = await ref
        .read(authStateNotifierProvider.notifier)
        .requestPasswordReset(email: email);

    if (mounted && success) {
      context.push(
        RouteNames.verifyEmailPath,
        extra: {
          'email': email,
          'isPasswordReset': true,
        },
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
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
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
                                    context.go(RouteNames.loginPath);
                                  }
                                },
                              ),
                              const LanguageSelectorButton(),
                            ],
                          ),

                          const SizedBox(height: 28),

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
                                    fontWeight: FontWeight.bold,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 8),
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                                  child: Text(
                                    localized.forgotPasswordSub,
                                    textAlign: TextAlign.center,
                                    style: AppTypography.bodyMedium.copyWith(
                                      color: AppColors.textMuted,
                                      height: 1.4,
                                    ),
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
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x33000000),
                                  blurRadius: 16,
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                // Error Message Banner if AuthState error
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
                                        const Icon(
                                          Icons.error_outline_rounded,
                                          color: Color(0xFFFF6B6B),
                                          size: 20,
                                        ),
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

                                // Reusable Email Input Field
                                AuthEmailField(
                                  label: localized.emailLabel,
                                  hintText: localized.emailHint,
                                  controller: _emailController,
                                  errorText: _emailError,
                                  onChanged: (val) {
                                    if (_emailError != null) {
                                      setState(() {
                                        _emailError = null;
                                      });
                                    }
                                  },
                                ),

                                const SizedBox(height: 16),

                                // Updated Info Card
                                AuthInfoCard(
                                  text: localized.passwordResetInfoCard,
                                ),

                                const SizedBox(height: 24),

                                // Primary Button: Send Reset Link
                                AuthPrimaryButton(
                                  text: localized.sendResetLink,
                                  isLoading: isLoading,
                                  onPressed: isLoading ? null : _handleSubmit,
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 24),

                          // Bottom Text: Remember your password? Login
                          Center(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  '${localized.rememberYourPassword} ',
                                  style: const TextStyle(
                                    color: AppColors.textMuted,
                                    fontSize: 14,
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () => context.go(RouteNames.loginPath),
                                  child: Text(
                                    localized.loginLink,
                                    style: const TextStyle(
                                      color: AppColors.accentGold,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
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
}
