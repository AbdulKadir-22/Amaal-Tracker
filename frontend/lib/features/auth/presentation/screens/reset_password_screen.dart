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
import '../../../../core/widgets/auth_info_card.dart';
import '../../../../core/widgets/auth_password_field.dart';
import '../../../../core/widgets/auth_primary_button.dart';
import '../../../../core/widgets/language_selector_button.dart';
import '../../../../core/widgets/password_match_indicator.dart';
import '../../../../core/widgets/password_strength_indicator.dart';
import '../../../../core/widgets/contact_support_footer.dart';
import '../providers/auth_state_provider.dart';

class ResetPasswordScreen extends ConsumerStatefulWidget {
  final String email;

  const ResetPasswordScreen({
    super.key,
    required this.email,
  });

  @override
  ConsumerState<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends ConsumerState<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
  final FocusNode _confirmFocusNode = FocusNode();

  String? _newPasswordError;
  String? _confirmPasswordError;

  @override
  void dispose() {
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    _confirmFocusNode.dispose();
    super.dispose();
  }

  void _handleResetPassword() async {
    FocusScope.of(context).unfocus();
    final currentLanguage = ref.read(languageProvider);
    final localized = LocalizedStrings.of(currentLanguage);

    final newPassword = _newPasswordController.text;
    final confirmPassword = _confirmPasswordController.text;

    bool hasError = false;

    if (newPassword.isEmpty || newPassword.length < 8) {
      setState(() {
        _newPasswordError = localized.invalidPassword;
      });
      hasError = true;
    } else {
      setState(() {
        _newPasswordError = null;
      });
    }

    if (confirmPassword.isEmpty || confirmPassword != newPassword) {
      setState(() {
        _confirmPasswordError = localized.passwordMismatch;
      });
      hasError = true;
    } else {
      setState(() {
        _confirmPasswordError = null;
      });
    }

    if (hasError) return;

    final success = await ref
        .read(authStateNotifierProvider.notifier)
        .resetPassword(
          email: widget.email,
          newPassword: newPassword,
          confirmPassword: confirmPassword,
        );

    if (mounted && success) {
      context.go(RouteNames.resetPasswordSuccessPath);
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
                                    context.go(
                                      RouteNames.verifyEmailPath,
                                      extra: {
                                        'email': widget.email,
                                        'isPasswordReset': true,
                                      },
                                    );
                                  }
                                },
                              ),
                              const LanguageSelectorButton(),
                            ],
                          ),

                          const SizedBox(height: 24),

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
                                    Icons.lock_outline_rounded,
                                    size: 36,
                                    color: AppColors.accentGold,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  localized.resetYourPassword,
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
                                    localized.resetPasswordSub,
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

                          const SizedBox(height: 24),

                          // Form Container Card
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
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                // AuthState Error Banner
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

                                // New Password Field
                                AuthPasswordField(
                                  label: localized.newPasswordLabel,
                                  hintText: localized.newPasswordHint,
                                  controller: _newPasswordController,
                                  errorText: _newPasswordError,
                                  autofillHints: const [AutofillHints.newPassword],
                                  textInputAction: TextInputAction.next,
                                  onChanged: (val) {
                                    setState(() {
                                      if (_newPasswordError != null) {
                                        _newPasswordError = null;
                                      }
                                    });
                                  },
                                ),

                                const SizedBox(height: 12),

                                // Password Strength Indicator
                                PasswordStrengthIndicator(
                                  password: _newPasswordController.text,
                                  localized: localized,
                                ),

                                const SizedBox(height: 18),

                                // Confirm New Password Field
                                AuthPasswordField(
                                  label: localized.confirmNewPasswordLabel,
                                  hintText: localized.confirmNewPasswordHint,
                                  controller: _confirmPasswordController,
                                  focusNode: _confirmFocusNode,
                                  errorText: _confirmPasswordError,
                                  autofillHints: const [AutofillHints.newPassword],
                                  textInputAction: TextInputAction.done,
                                  onChanged: (val) {
                                    setState(() {
                                      if (_confirmPasswordError != null) {
                                        _confirmPasswordError = null;
                                      }
                                    });
                                  },
                                ),

                                const SizedBox(height: 10),

                                // Password Match Indicator
                                PasswordMatchIndicator(
                                  password: _newPasswordController.text,
                                  confirmPassword: _confirmPasswordController.text,
                                  localized: localized,
                                ),

                                const SizedBox(height: 24),

                                // Reset Password Primary Button
                                AuthPrimaryButton(
                                  text: localized.resetPasswordButton,
                                  isLoading: isLoading,
                                  onPressed: isLoading ? null : _handleResetPassword,
                                ),

                                const SizedBox(height: 16),

                                // Information Card
                                AuthInfoCard(
                                  text: localized.signedOutFromDevicesInfo,
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 20),

                          // Contact Support Section
                          // Center(
                          //   child: Row(
                          //     mainAxisAlignment: MainAxisAlignment.center,
                          //     children: [
                          //       Text(
                          //         '${localized.needHelp} ',
                          //         style: const TextStyle(
                          //           color: AppColors.textMuted,
                          //           fontSize: 13.5,
                          //         ),
                          //       ),
                          //       TextButton.icon(
                          //         onPressed: () {
                          //           ScaffoldMessenger.of(context).showSnackBar(
                          //             SnackBar(
                          //               content: Text('${localized.contactSupport}: support@amaaltracker.app'),
                          //               behavior: SnackBarBehavior.floating,
                          //             ),
                          //           );
                          //         },
                          //         icon: const Icon(
                          //           Icons.headset_mic_outlined,
                          //           size: 16,
                          //           color: AppColors.accentGold,
                          //         ),
                          //         label: Text(
                          //           localized.contactSupport,
                          //           style: const TextStyle(
                          //             color: AppColors.accentGold,
                          //             fontWeight: FontWeight.w600,
                          //             fontSize: 13.5,
                          //           ),
                          //         ),
                          //         style: TextButton.styleFrom(
                          //           padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          //           minimumSize: Size.zero,
                          //           tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          //         ),
                          //       ),
                          //     ],
                          //   ),
                          // ),

                          // Contact Support Section
                          ContactSupportFooter(localized: localized),

                          const SizedBox(height: 12),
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
