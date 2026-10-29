import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../constants/app/app_strings.dart';
import '../../../../constants/enums/gender.dart';
import '../../../../core/widgets/module_background.dart';
import '../../../home/presentation/providers/home_state_provider.dart';
import '../../../home/presentation/widgets/home_background.dart';
import '../../domain/entities/nafl_prayer_entity.dart';
import '../providers/nafl_provider.dart';
import '../widgets/nafl/nafl_learn_sheet.dart';
import '../widgets/nafl/nafl_log_sheet.dart';
import '../widgets/nafl/nafl_prayer_card.dart';
import '../widgets/period_mode_banner.dart';

class NaflPrayersScreen extends ConsumerStatefulWidget {
  const NaflPrayersScreen({super.key});

  @override
  ConsumerState<NaflPrayersScreen> createState() => _NaflPrayersScreenState();
}

class _NaflPrayersScreenState extends ConsumerState<NaflPrayersScreen> {
  bool _isBannerDismissed = false;

  void _showRemoveConfirmation(NaflPrayerEntity prayer) {
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          AppStrings.naflRemoveLogConfirmTitle,
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        content: Text(
          'Are you sure you want to remove today\'s completed log for ${prayer.name}?',
          style: const TextStyle(fontSize: 14, color: AppColors.onSurfaceMuted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(),
            child: const Text(
              AppStrings.naflCancel,
              style: TextStyle(color: AppColors.onSurfaceMuted),
            ),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(dialogCtx).pop();
              await ref.read(naflActionProvider).removeLog(prayer.id);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('${prayer.name} log removed'),
                    backgroundColor: AppColors.onSurface,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                );
              }
            },
            child: const Text(
              AppStrings.naflRemove,
              style: TextStyle(
                color: AppColors.error,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final homeState = ref.watch(homeStateProvider);
    final catalogState = ref.watch(naflCatalogProvider);
    final todayLogsState = ref.watch(naflTodayLogsProvider);

    // Menstrual Mode check from existing source of truth
    final bool isPeriodMode =
        homeState.gender == Gender.female && homeState.isMenstrualModeActive;

    HomeBackgroundMode bgMode = HomeBackgroundMode.defaultMode;
    if (homeState.isRamadanMode) {
      bgMode = HomeBackgroundMode.ramadan;
    } else if (isPeriodMode) {
      bgMode = HomeBackgroundMode.menstrual;
    }

    final isDark = bgMode != HomeBackgroundMode.defaultMode;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: ModuleBackground(
        mode: bgMode,
        headerContent: Padding(
          padding: const EdgeInsets.only(top: 8.0, bottom: 8.0),
          child: _buildTopAppBar(context, isDark),
        ),
        bodyContent: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(
            16.0,
            12.0,
            16.0,
            AppSpacing.floatingNavBarContentPadding + 20,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Period mode banner if active
              if (isPeriodMode && !_isBannerDismissed)
                PeriodModeBanner(
                  onDismiss: () => setState(() => _isBannerDismissed = true),
                ),

              // Info / Learn Banner
              GestureDetector(
                onTap: () => NaflLearnSheet.show(context),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 20),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0FDF4),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFDCFCE7)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: const BoxDecoration(
                          color: Color(0xFFDCFCE7),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.spa_outlined,
                          size: 18,
                          color: Color(0xFF15803D),
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          AppStrings.naflBannerText,
                          style: TextStyle(
                            fontSize: 12,
                            height: 1.35,
                            color: Color(0xFF166534),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(
                        Icons.chevron_right_rounded,
                        size: 20,
                        color: Color(0xFF15803D),
                      ),
                    ],
                  ),
                ),
              ),

              // Section Titles
              const Text(
                AppStrings.naflSectionTitle,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.onSurfaceStrong,
                ),
              ),
              const SizedBox(height: 2),
              const Text(
                AppStrings.naflSectionSubtitle,
                style: TextStyle(
                  fontSize: 12.5,
                  color: AppColors.onSurfaceMuted,
                ),
              ),
              const SizedBox(height: 16),

              // Prayers List
              if (catalogState.isLoading)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 40.0),
                    child: CircularProgressIndicator(),
                  ),
                )
              else if (catalogState.errorMessage != null)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 40.0),
                    child: Text(
                      catalogState.errorMessage!,
                      style: const TextStyle(color: AppColors.error),
                    ),
                  ),
                )
              else
                ...catalogState.prayers.map((prayer) {
                  final isCompleted =
                      todayLogsState.isCompletedToday(prayer.id);

                  return NaflPrayerCard(
                    prayer: prayer,
                    isCompletedToday: isCompleted,
                    isPeriodMode: isPeriodMode,
                    onTap: () {
                      context.push(
                        RouteNames.naflPrayerDetailsPath
                            .replaceFirst(':prayerId', prayer.id),
                      );
                    },
                    onCheckTap: () {
                      if (isCompleted) {
                        _showRemoveConfirmation(prayer);
                      } else {
                        NaflLogSheet.show(
                          context,
                          prayer: prayer,
                          existingLog: null,
                          showNoteField: false,
                        );
                      }
                    },
                  );
                }),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopAppBar(BuildContext context, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
      child: Row(
        children: [
          // Circular Back Button
          GestureDetector(
            onTap: () => context.pop(),
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isDark
                    ? Colors.white.withValues(alpha: 0.12)
                    : AppColors.surface,
                border: Border.all(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.2)
                      : AppColors.surfaceBorder,
                ),
              ),
              child: Icon(
                Icons.arrow_back_rounded,
                color: isDark ? Colors.white : AppColors.onSurface,
                size: 20,
              ),
            ),
          ),
          const SizedBox(width: 14),

          // Title & Subtitle
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppStrings.naflPrayersTitle,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  AppStrings.naflPrayersSubtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: Color(0xFFD1FAE5),
                  ),
                ),
              ],
            ),
          ),

          // Learn action
          InkWell(
            onTap: () => NaflLearnSheet.show(context),
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.all(4.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Icon(
                    Icons.menu_book_outlined,
                    color: Colors.white,
                    size: 22,
                  ),
                  SizedBox(height: 2),
                  Text(
                    AppStrings.naflLearn,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
