import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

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
import '../../domain/models/ibadah_progress.dart';
import '../providers/report_period_provider.dart';
import '../providers/reports_provider.dart';
import '../widgets/completion_trend_chart.dart';
import '../widgets/daily_overview_card.dart';
import '../widgets/ibadah_progress_section.dart';
import '../widgets/report_empty_state.dart';
import '../widgets/report_loading_state.dart';
import '../widgets/reports_date_navigator.dart';
import '../widgets/reports_period_selector.dart';

/// Reports Screen (Phase 4 UI).
///
/// Clean Architecture presentation screen for the Reports module.
/// Provides period navigation (Daily, Weekly, Monthly, Yearly), date range shifting,
/// aggregated overview ring with stat counts, ibadah progress breakdown,
/// adaptive completion trend bar chart, and motivational reflection.
class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final homeState = ref.watch(homeStateProvider);
    final periodState = ref.watch(reportPeriodProvider);
    final reportsState = ref.watch(reportsProvider);
    final periodNotifier = ref.read(reportPeriodProvider.notifier);
    final reportsNotifier = ref.read(reportsProvider.notifier);

    // English strings fallback if not overridden
    final strings = LocalizedStrings.of(AppLanguage.english);

    // Dynamic mode-aware theme resolution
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
          title: strings.reportsTitle,
          subtitle: strings.reportsSubtitle,
        ),
        bodyContent: RefreshIndicator(
          color: AppColors.primaryLight,
          onRefresh: reportsNotifier.refresh,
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
                // ── 1. Progress Tab Bar (Shared) ──
                ProgressTabBar(
                  selectedTab: ProgressTab.reports,
                  onTabSelected: (tab) {
                    if (tab != ProgressTab.reports) {
                      ScaffoldMessenger.of(context).hideCurrentSnackBar();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            '${_tabTitle(tab, strings)} tab coming soon',
                          ),
                          duration: const Duration(seconds: 2),
                          backgroundColor: AppColors.primaryDark,
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    }
                  },
                ),

                const SizedBox(height: AppSpacing.md),

                // ── 2. Period Selector (Daily | Weekly | Monthly | Yearly) ──
                ReportsPeriodSelector(
                  selectedPeriod: periodState.period,
                  onPeriodSelected: periodNotifier.setPeriod,
                ),

                const SizedBox(height: AppSpacing.xs),

                // ── 3. Date Navigator (< 2 May 2025 >) ──
                ReportsDateNavigator(
                  range: periodState.range,
                  canGoPrevious: periodState.canGoPrevious,
                  canGoNext: periodState.canGoNext,
                  isCurrent: periodState.isCurrent,
                  onPreviousTap: periodNotifier.goToPrevious,
                  onNextTap: periodNotifier.goToNext,
                  onTodayTap: periodNotifier.goToToday,
                ),

                // Subtle in-flight progress bar when refreshing without flashing skeleton
                if (reportsState.isRefreshing)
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

                const SizedBox(height: AppSpacing.sm),

                // ── 4. Main Body Status Switcher ──
                _buildBodyContent(
                  context: context,
                  state: reportsState,
                  periodState: periodState,
                  strings: strings,
                  onRetry: reportsNotifier.retry,
                  onTileTap: (type) {
                    context.push('/reports/detail/${type.key}');
                  },
                  onViewDetailsTap: () {
                    context.push('/reports/detail/${IbadahType.salah.key}');
                  },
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
    required ReportsState state,
    required ReportPeriodState periodState,
    required LocalizedStrings strings,
    required Future<void> Function() onRetry,
    required ValueChanged<IbadahType> onTileTap,
    required VoidCallback onViewDetailsTap,
  }) {
    // 1. Initial Loading (no prior data)
    if (state.status == ReportsStatus.loading && state.summary == null) {
      return const ReportLoadingState();
    }

    // 2. Fatal Error (no prior data)
    if (state.status == ReportsStatus.error && state.summary == null) {
      return _buildErrorCard(context, strings, onRetry);
    }

    // 3. Empty Range (zero activity across all modules)
    if (state.status == ReportsStatus.empty) {
      return const ReportEmptyState();
    }

    // 4. Populated Data (or stale data during reload)
    final summary = state.summary;
    if (summary == null) {
      return const ReportLoadingState();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Non-blocking error banner if a reload failed while retaining stale data
        if (state.error != null) ...[
          _buildStaleErrorBanner(strings, onRetry),
          const SizedBox(height: AppSpacing.md),
        ],

        // Overview Card
        DailyOverviewCard(
          period: periodState.period,
          summary: summary,
        ),

        const SizedBox(height: AppSpacing.md),

        // Ibadah Progress Section
        IbadahProgressSection(
          items: state.ibadahProgress,
          onTileTap: onTileTap,
          onViewDetailsTap: onViewDetailsTap,
        ),

        const SizedBox(height: AppSpacing.md),

        // Completion Trend Chart
        CompletionTrendChart(
          points: state.trend,
          period: periodState.period,
        ),

        const SizedBox(height: AppSpacing.md),

        // Motivational Banner
        const ProgressQuoteBanner(),
      ],
    );
  }

  Widget _buildErrorCard(
    BuildContext context,
    LocalizedStrings strings,
    Future<void> Function() onRetry,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.xl,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.surfaceBorder.withValues(alpha: 0.8),
          width: 1,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: const Color(0xFFFEE2E2),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.error_outline_rounded,
              color: AppColors.error,
              size: 28,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            strings.reportsErrorTitle,
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.onSurfaceStrong,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            strings.reportsErrorMessage,
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: 13,
              fontWeight: FontWeight.w400,
              color: AppColors.onSurfaceMuted,
              height: 1.4,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          ElevatedButton.icon(
            onPressed: () => onRetry(),
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: Text(strings.reportsRetry),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryLight,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 10,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStaleErrorBanner(
    LocalizedStrings strings,
    Future<void> Function() onRetry,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF2F2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFEE2E2), width: 1),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.info_outline_rounded,
            color: AppColors.error,
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              strings.reportsErrorMessage,
              style: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppColors.error,
              ),
            ),
          ),
          TextButton(
            onPressed: () => onRetry(),
            child: Text(
              strings.reportsRetry,
              style: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.error,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _tabTitle(ProgressTab tab, LocalizedStrings strings) {
    switch (tab) {
      case ProgressTab.overview:
        return strings.progressTabOverview;
      case ProgressTab.reports:
        return strings.progressTabReports;
      case ProgressTab.prayer:
        return strings.progressTabPrayer;
      case ProgressTab.quranDhikr:
        return strings.progressTabQuranDhikr;
      case ProgressTab.achievements:
        return strings.progressTabAchievements;
      case ProgressTab.share:
        return strings.progressTabShare;
    }
  }
}
