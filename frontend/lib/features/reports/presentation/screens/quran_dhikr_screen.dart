import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../app/di/providers.dart' show dayRolloverProvider;
import '../../../../app/localization/app_strings_localized.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../constants/enums/app_language.dart';
import '../../../../constants/enums/gender.dart';
import '../../../../core/widgets/module_background.dart';
import '../../../../core/widgets/progress_quote_banner.dart';
import '../../../../core/widgets/progress_section_header.dart';
import '../../../../core/widgets/progress_tab_bar.dart';
import '../../../home/presentation/providers/home_state_provider.dart';
import '../../../home/presentation/widgets/home_background.dart';
import '../../../home/presentation/widgets/home_sidebar.dart';
import '../providers/quran_dhikr_provider.dart';
import '../widgets/quran_dhikr/dhikr_progress_card.dart';
import '../widgets/quran_dhikr/quran_dhikr_mode_toggle.dart';
import '../widgets/quran_dhikr/quran_progress_card.dart';
import '../widgets/report_loading_state.dart';

/// Screen 3 of the Progress module: Quran & Dhikr dashboard.
///
/// Implements the written specification with a segmented mode toggle
/// switching between Quran recitation and Dhikr remembrance dashboards.
class QuranDhikrScreen extends ConsumerWidget {
  const QuranDhikrScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(quranDhikrNotifierProvider);
    final notifier = ref.read(quranDhikrNotifierProvider.notifier);
    final today = ref.watch(dayRolloverProvider);
    final homeState = ref.watch(homeStateProvider);

    final strings = LocalizedStrings.of(AppLanguage.english);

    // Resolve dynamic background mode (Ramadan / Menstrual / Default)
    HomeBackgroundMode bgMode = HomeBackgroundMode.defaultMode;
    if (homeState.isRamadanMode) {
      bgMode = HomeBackgroundMode.ramadan;
    } else if (homeState.gender == Gender.female &&
        homeState.isMenstrualModeActive) {
      bgMode = HomeBackgroundMode.menstrual;
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      drawer: const HomeSidebar(),
      body: ModuleBackground(
        mode: bgMode,
        headerContent: ProgressSectionHeader(
          title: strings.progressTabQuranDhikr,
          subtitle: strings.quranDhikrSubtitle,
        ),
        bodyContent: RefreshIndicator(
          color: AppColors.primaryLight,
          onRefresh: notifier.refresh,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.floatingNavBarContentPadding,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Shared Progress Tab Bar
                const ProgressTabBar(
                  selectedTab: ProgressTab.quranDhikr,
                ),

                const SizedBox(height: AppSpacing.md),

                // Subtle in-flight progress bar when refreshing without flashing skeleton
                if (state.isRefreshing)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 4),
                    child: LinearProgressIndicator(
                      backgroundColor: Colors.transparent,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppColors.primaryLight,
                      ),
                      minHeight: 2,
                    ),
                  ),

                // 2. Mode Toggle (Quran | Dhikr)
                QuranDhikrModeToggle(
                  selectedMode: state.mode,
                  onModeChanged: notifier.setMode,
                ),

                const SizedBox(height: AppSpacing.md),

                // 3. Main Dashboard Body
                _buildBodyContent(
                  context: context,
                  state: state,
                  notifier: notifier,
                  today: today,
                  strings: strings,
                ),

                const SizedBox(height: AppSpacing.md),

                // 4. Motivational Quote Banner
                ProgressQuoteBanner(
                  quote: strings.quranDhikrQuote,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBodyContent({
    required BuildContext context,
    required QuranDhikrState state,
    required QuranDhikrNotifier notifier,
    required DateTime today,
    required LocalizedStrings strings,
  }) {
    // 1. Full Initial Loading
    if (state.status == QuranDhikrStatus.loading &&
        state.quranSummary == null &&
        state.dhikrSummary == null) {
      return const ReportLoadingState();
    }

    // 2. Full Fatal Error
    if (state.status == QuranDhikrStatus.error &&
        state.quranSummary == null &&
        state.dhikrSummary == null) {
      return _buildErrorCard(context, strings, notifier.refresh);
    }

    // 3. Active Mode Dashboard
    if (state.mode == QuranDhikrMode.quran) {
      if (state.quranSummary != null) {
        return QuranProgressCard(
          summary: state.quranSummary!,
          selectedPeriod: state.quranPeriod,
          onPeriodChanged: notifier.setQuranPeriod,
        );
      }
      return const ReportLoadingState();
    } else {
      if (state.dhikrSummary != null) {
        return DhikrProgressCard(
          summary: state.dhikrSummary!,
          selectedPeriod: state.dhikrPeriod,
          onPeriodChanged: notifier.setDhikrPeriod,
          today: today,
        );
      }
      return const ReportLoadingState();
    }
  }

  Widget _buildErrorCard(
    BuildContext context,
    LocalizedStrings strings,
    Future<void> Function() onRetry,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.errorBg,
          width: 1,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: const BoxDecoration(
              color: AppColors.errorBg,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.error_outline_rounded,
              color: AppColors.error,
              size: 26,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            strings.reportsErrorTitle,
            style: GoogleFonts.inter(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.onSurfaceStrong,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            strings.reportsErrorMessage,
            style: GoogleFonts.inter(
              fontSize: 13,
              fontWeight: FontWeight.w400,
              color: AppColors.onSurfaceMuted,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.md),
          ElevatedButton.icon(
            onPressed: () => onRetry(),
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: Text(strings.reportsRetry),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryDark,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.sm,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
