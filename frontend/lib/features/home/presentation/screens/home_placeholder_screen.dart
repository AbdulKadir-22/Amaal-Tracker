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
    String? userGender = 'Not specified';
    bool isOffline = false;
    int pendingSyncCount = 0;
    bool isSyncing = false;

    if (authState is AuthAuthenticated) {
      userName = authState.user.name;
      userEmail = authState.user.email;
      userGender = authState.user.gender ?? 'Not specified';
      isOffline = authState.isOffline;
      pendingSyncCount = authState.pendingSyncCount;
      isSyncing = authState.isSyncing;
    }

    return Scaffold(
      backgroundColor: AppColors.primaryDark,
      body: Directionality(
        textDirection: currentLanguage.isRtl ? TextDirection.rtl : TextDirection.ltr,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // 1. Background Image
            Positioned.fill(
              child: Image.asset(
                ImageAssets.splashBg,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    Container(color: AppColors.primaryDark),
              ),
            ),

            // 2. Dark Gradient Overlay
            Positioned.fill(
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xCC011C13),
                      Color(0xF502291B),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
            ),

            // 3. Main Dashboard Content
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
                child: Column(
                  children: [
                    // Top App Bar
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

                    const SizedBox(height: 16),

                    // Network & Session Banner
                    _buildNetworkStatusBanner(
                      context,
                      ref,
                      isOffline: isOffline,
                      pendingCount: pendingSyncCount,
                      isSyncing: isSyncing,
                    ),

                    const SizedBox(height: 16),

                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          children: [
                            // Local User Profile Card (Hive Cached)
                            _buildProfileCard(
                              context,
                              ref,
                              name: userName,
                              email: userEmail,
                              gender: userGender,
                              localized: localized,
                            ),

                            const SizedBox(height: 16),

                            // Offline Queue & Auto-Sync Card
                            _buildSyncStatusCard(
                              context,
                              ref,
                              isOffline: isOffline,
                              pendingCount: pendingSyncCount,
                              isSyncing: isSyncing,
                            ),

                            const SizedBox(height: 24),

                            // Logout Button
                            AppButton.secondary(
                              text: localized.logout,
                              icon: Icons.logout_rounded,
                              onPressed: () async {
                                await ref
                                    .read(authStateNotifierProvider.notifier)
                                    .logout();
                                if (context.mounted) {
                                  context.go(RouteNames.welcomePath);
                                }
                              },
                            ),
                            const SizedBox(height: 16),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNetworkStatusBanner(
    BuildContext context,
    WidgetRef ref, {
    required bool isOffline,
    required int pendingCount,
    required bool isSyncing,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: isOffline
            ? const Color(0x33F59E0B)
            : const Color(0x3310B981),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isOffline
              ? const Color(0x88F59E0B)
              : const Color(0x8810B981),
        ),
      ),
      child: Row(
        children: [
          Icon(
            isOffline ? Icons.wifi_off_rounded : Icons.wifi_rounded,
            color: isOffline ? const Color(0xFFFBBF24) : const Color(0xFF34D399),
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  isOffline ? 'Offline Mode' : 'Online Session',
                  style: TextStyle(
                    color: isOffline ? const Color(0xFFFBBF24) : const Color(0xFF34D399),
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                Text(
                  isOffline
                      ? 'Local Hive storage active • Session retained offline'
                      : 'Authenticated • Automatic background sync enabled',
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 11.5,
                  ),
                ),
              ],
            ),
          ),

          // Simulation Toggle Button
          InkWell(
            onTap: () {
              ref
                  .read(authStateNotifierProvider.notifier)
                  .toggleSimulatedConnectivity(!isOffline);
            },
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0x33FFFFFF),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0x44FFFFFF)),
              ),
              child: Text(
                isOffline ? 'Go Online' : 'Go Offline',
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileCard(
    BuildContext context,
    WidgetRef ref, {
    required String name,
    required String email,
    required String? gender,
    required LocalizedStrings localized,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20.0),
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
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0x4402291B),
              border: Border.all(color: AppColors.accentGold, width: 2),
            ),
            child: const Icon(
              Icons.person_rounded,
              size: 40,
              color: AppColors.accentGold,
            ),
          ),
          const SizedBox(height: 14),

          Text(
            name,
            style: AppTypography.headlineMedium.copyWith(
              fontSize: 22,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            email,
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 8),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0x22D4AF37),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0x55D4AF37)),
            ),
            child: Text(
              'Gender: ${gender ?? 'Unspecified'}',
              style: const TextStyle(
                color: AppColors.accentGold,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Offline Profile Edit Action Button
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.accentGold,
              side: const BorderSide(color: AppColors.accentGold),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: const Icon(Icons.edit_rounded, size: 18),
            label: const Text('Update Profile (Works Offline)'),
            onPressed: () {
              _showUpdateGenderModal(context, ref, currentGenderStr: gender);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSyncStatusCard(
    BuildContext context,
    WidgetRef ref, {
    required bool isOffline,
    required int pendingCount,
    required bool isSyncing,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18.0),
      decoration: BoxDecoration(
        color: const Color(0x3302291B),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: pendingCount > 0
              ? const Color(0x88F59E0B)
              : const Color(0x4426B079),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    pendingCount > 0
                        ? Icons.sync_problem_rounded
                        : Icons.cloud_done_rounded,
                    color: pendingCount > 0
                        ? const Color(0xFFFBBF24)
                        : const Color(0xFF34D399),
                    size: 22,
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    'Pending Sync Queue',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: pendingCount > 0
                      ? const Color(0x44F59E0B)
                      : const Color(0x4410B981),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '$pendingCount Queued',
                  style: TextStyle(
                    color: pendingCount > 0
                        ? const Color(0xFFFBBF24)
                        : const Color(0xFF34D399),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          Text(
            pendingCount > 0
                ? 'You have $pendingCount offline action(s) stored in local Hive box. When connectivity returns, changes auto-sync with backend.'
                : 'All local changes are fully synchronized with the server.',
            style: const TextStyle(
              color: AppColors.textMuted,
              fontSize: 12.5,
              height: 1.4,
            ),
          ),

          const SizedBox(height: 14),

          Row(
            children: [
              if (isSyncing) ...[
                const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.accentGold,
                  ),
                ),
                const SizedBox(width: 10),
                const Text(
                  'Synchronizing with backend...',
                  style: TextStyle(
                    color: AppColors.accentGold,
                    fontSize: 12,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ] else if (pendingCount > 0 && !isOffline) ...[
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFD4AF37),
                      foregroundColor: AppColors.primaryDark,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    icon: const Icon(Icons.sync_rounded, size: 18),
                    label: const Text('Sync Queue Now'),
                    onPressed: () {
                      ref
                          .read(authStateNotifierProvider.notifier)
                          .triggerManualSync();
                    },
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  void _showUpdateGenderModal(
    BuildContext context,
    WidgetRef ref, {
    required String? currentGenderStr,
  }) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF02291B),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Select Gender Profile',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'If offline, profile updates instantly in Hive and enqueues to sync queue.',
                style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.accentGold,
                        side: const BorderSide(color: AppColors.accentGold),
                      ),
                      onPressed: () {
                        ref
                            .read(authStateNotifierProvider.notifier)
                            .updateProfile(gender: Gender.male);
                        Navigator.pop(context);
                      },
                      child: const Text('Male'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.accentGold,
                        side: const BorderSide(color: AppColors.accentGold),
                      ),
                      onPressed: () {
                        ref
                            .read(authStateNotifierProvider.notifier)
                            .updateProfile(gender: Gender.female);
                        Navigator.pop(context);
                      },
                      child: const Text('Female'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }
}
