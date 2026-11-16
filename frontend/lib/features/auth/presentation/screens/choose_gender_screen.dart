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
import '../../../../constants/enums/gender.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/auth_back_button.dart';
import '../../../../core/widgets/language_selector_button.dart';
import '../../../../core/widgets/security_info_card.dart';
import '../providers/auth_state_provider.dart';
import '../widgets/gender_selection_card.dart';

class ChooseGenderScreen extends ConsumerStatefulWidget {
  final bool isGuest;

  const ChooseGenderScreen({super.key, this.isGuest = false});

  @override
  ConsumerState<ChooseGenderScreen> createState() => _ChooseGenderScreenState();
}

class _ChooseGenderScreenState extends ConsumerState<ChooseGenderScreen> {
  Gender? _selectedGender;

  bool get _isGuestMode =>
      widget.isGuest || ref.read(authStateNotifierProvider) is AuthGuest;

  void _onContinue() async {
    if (_selectedGender == null) return;

    FocusScope.of(context).unfocus();

    bool success;
    if (_isGuestMode) {
      success = await ref
          .read(authStateNotifierProvider.notifier)
          .completeGuestProfile(gender: _selectedGender!);
    } else {
      success = await ref
          .read(authStateNotifierProvider.notifier)
          .completeProfile(gender: _selectedGender!);
    }

    if (mounted && success) {
      final prefService = ref.read(preferenceServiceProvider);
      await prefService.setHasExplicitlySelectedGender(true);
      if (!mounted) return;
      final hasCompletedOnboarding =
          prefService.getPermissionOnboardingCompleted();
      if (!hasCompletedOnboarding) {
        context.go(RouteNames.permissionOnboardingPath);
      } else {
        context.go(RouteNames.homePath);
      }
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

            // 3. Main Screen Content
            SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20.0,
                  vertical: 12.0,
                ),
                child: Column(
                  children: [
                    // Top Bar: Back Button & Language Selector
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        AuthBackButton(
                          isRtl: currentLanguage.isRtl,
                          onPressed: () {
                            if (_isGuestMode) {
                              if (context.canPop()) {
                                context.pop();
                              } else {
                                context.go(RouteNames.welcomePath);
                              }
                            } else {
                              if (context.canPop()) {
                                context.pop();
                              } else {
                                context.go(RouteNames.verifyEmailPath);
                              }
                            }
                          },
                        ),
                        const LanguageSelectorButton(),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Header Logo Emblem
                    _buildLogoEmblem(),

                    const SizedBox(height: 20),

                    // Title: Choose Your Gender (with "Gender" in gold accent)
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: localized.chooseYourGenderTitlePrefix,
                            style: AppTypography.headlineMedium.copyWith(
                              fontSize: 28,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          TextSpan(
                            text: localized.chooseYourGenderTitleHighlight,
                            style: AppTypography.headlineMedium.copyWith(
                              fontSize: 28,
                              fontWeight: FontWeight.w700,
                              color: AppColors.accentGold,
                            ),
                          ),
                        ],
                      ),
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 8),

                    // Subtitle: This helps us personalize your experience better.
                    Text(
                      localized.chooseGenderSub,
                      style: AppTypography.bodyMedium.copyWith(
                        color: AppColors.textMuted,
                        fontSize: 14,
                      ),
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 28),

                    // Error Banner (if AuthState error)
                    if (authState is AuthError) ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        margin: const EdgeInsets.only(bottom: 20),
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
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],

                    // Gender Selection Cards (Male & Female side-by-side)
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          GenderSelectionCard(
                            gender: Gender.male,
                            isSelected: _selectedGender == Gender.male,
                            title: localized.male,
                            subtitle: localized.selectIfMale,
                            onTap: () {
                              setState(() {
                                _selectedGender = Gender.male;
                              });
                            },
                          ),
                          const SizedBox(width: 16),
                          GenderSelectionCard(
                            gender: Gender.female,
                            isSelected: _selectedGender == Gender.female,
                            title: localized.female,
                            subtitle: localized.selectIfFemale,
                            onTap: () {
                              setState(() {
                                _selectedGender = Gender.female;
                              });
                            },
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 28),

                    // Reusable Privacy Information Card
                    SecurityInfoCard(
                      localized: localized,
                      title: localized.genderPrivacyTitle,
                      subtitle: localized.genderPrivacySub,
                      icon: Icons.shield_outlined,
                    ),

                    const SizedBox(height: 24),

                    // Continue Button
                    AppButton.primary(
                      text: localized.continueButton,
                      icon: Icons.arrow_forward_rounded,
                      isLoading: isLoading,
                      onPressed: _selectedGender != null && !isLoading
                          ? _onContinue
                          : null,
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
      width: 96,
      height: 96,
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
}
