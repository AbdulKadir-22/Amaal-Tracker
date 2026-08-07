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
import '../../../../core/widgets/language_selector_button.dart';
import '../../../auth/presentation/providers/auth_state_provider.dart';

class HomePlaceholderScreen extends ConsumerWidget {
  const HomePlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentLanguage = ref.watch(languageProvider);
    final localized = LocalizedStrings.of(currentLanguage);
    final authState = ref.watch(authStateNotifierProvider);

    String userName = 'Beloved User';
    String userEmail = 'user@amaal.app';

    if (authState is AuthAuthenticated) {
      userName = authState.user.name;
      userEmail = authState.user.email;
    }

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
                ImageAssets.splashBg,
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
                      Color(0xBB011C13),
                      Color(0xEE02291B),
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
                  children: [
                    // Top Bar
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Image.asset(
                              IconAssets.appIconForeground,
                              width: 36,
                              height: 36,
                            ),
                            const SizedBox(width: 10),
                            Text(
                              'Amaal Tracker',
                              style: AppTypography.brandAmaal.copyWith(
                                fontSize: 20,
                              ),
                            ),
                          ],
                        ),
                        const LanguageSelectorButton(),
                      ],
                    ),

                    const Spacer(),

                    // Profile Card
                    Container(
                      padding: const EdgeInsets.all(24.0),
                      decoration: BoxDecoration(
                        color: const Color(0x55043322),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: const Color(0x44E5C158)),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x33000000),
                            blurRadius: 16,
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: const Color(0x4402291B),
                              border: Border.all(color: AppColors.accentGold, width: 2),
                            ),
                            child: const Icon(
                              Icons.person_rounded,
                              size: 44,
                              color: AppColors.accentGold,
                            ),
                          ),
                          const SizedBox(height: 16),

                          Text(
                            userName,
                            style: AppTypography.headlineMedium.copyWith(
                              fontSize: 24,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            userEmail,
                            style: AppTypography.bodyMedium.copyWith(
                              color: AppColors.textMuted,
                            ),
                          ),

                          const SizedBox(height: 20),

                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 12),
                            decoration: BoxDecoration(
                              color: const Color(0x3326B079),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: const Color(0x5526B079)),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.check_circle_rounded,
                                  color: Color(0xFF26B079),
                                  size: 22,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    localized.homePlaceholderWelcome,
                                    style: const TextStyle(
                                      color: AppColors.textPrimary,
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 24),

                          AppButton.secondary(
                            text: localized.logout,
                            icon: Icons.logout_rounded,
                            onPressed: () {
                              ref.read(authStateNotifierProvider.notifier).logout();
                              context.go(RouteNames.welcomePath);
                            },
                          ),
                        ],
                      ),
                    ),

                    const Spacer(),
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
