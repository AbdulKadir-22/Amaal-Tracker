import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../app/localization/app_strings_localized.dart';
import '../../../../app/router/route_names.dart';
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
import '../providers/report_detail_provider.dart';
import '../providers/report_period_provider.dart';
import '../widgets/detail/report_detail_history_section.dart';
import '../widgets/detail/report_detail_period_summary_card.dart';
import '../widgets/detail/report_detail_progress_chart.dart';
import '../widgets/detail/report_detail_stats_section.dart';
import '../widgets/report_empty_state.dart';
import '../widgets/report_loading_state.dart';
import '../widgets/reports_date_navigator.dart';
import '../widgets/reports_period_selector.dart';

/// Prayer Report Screen (Milestone 5 / Prayer Tab).
///
/// Implements the Salah Report Detail experience embedded seamlessly inside the
/// Progress tab shell frame:
/// - Shared Progress section header with hamburger menu.
/// - ProgressTabBar with [ProgressTab.prayer] selected.
/// - Bound to the shared [reportPeriodProvider] for cross-tab period parity.
/// - Reuses Phase 5 widgets: period selector, date navigator, hero summary card,
///   2x2 statistics grid, progress chart, and activity history.
/// - Features a prominent "View full Salah history" quick-link navigating to `/salah-history`.
class PrayerReportScreen extends ConsumerWidget {
  const PrayerReportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const type = IbadahType.salah;

    final homeState = ref.watch(homeStateProvider);
    final periodState = ref.watch(reportPeriodProvider);
    final detailState = ref.watch(reportDetailProvider(type));
    final periodNotifier = ref.read(reportPeriodProvider.notifier);
    final detailNotifier = ref.read(reportDetailProvider(type).notifier);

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
        headerContent: const ProgressSectionHeader(
          title: 'Prayer',
          subtitle: 'Track your prayer consistency and spiritual dedication.',
        ),
        bodyContent: RefreshIndicator(
          color: AppColors.primaryLight,
          onRefresh: () => detailNotifier.loadForRange(periodState.range),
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
                // ── 1. Progress Tab Bar (Prayer selected) ──
                const ProgressTabBar(
                  selectedTab: ProgressTab.prayer,
                ),
                const SizedBox(height: AppSpacing.md),

                // ── 2. Period Selector (Daily | Weekly | Monthly | Yearly) ──
                ReportsPeriodSelector(
                  selectedPeriod: periodState.period,
                  onPeriodSelected: periodNotifier.setPeriod,
                ),
                const SizedBox(height: AppSpacing.xs),

                // ── 3. Date Navigator (< Date >) ──
                ReportsDateNavigator(
                  range: periodState.range,
                  canGoPrevious: periodState.canGoPrevious,
                  canGoNext: periodState.canGoNext,
                  isCurrent: periodState.isCurrent,
                  onPreviousTap: periodNotifier.goToPrevious,
                  onNextTap: periodNotifier.goToNext,
                  onTodayTap: periodNotifier.goToToday,
                ),

                // In-flight refresh bar
                if (detailState.isRefreshing)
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

                // ── 4. Main Detail Content ──
                _buildBodyContent(
                  context: context,
                  state: detailState,
                  periodState: periodState,
                  strings: strings,
                  onRetry: detailNotifier.retry,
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
    required ReportDetailState state,
    required ReportPeriodState periodState,
    required LocalizedStrings strings,
    required Future<void> Function() onRetry,
  }) {
    if (state.status == ReportDetailStatus.loading && state.progress == null) {
      return const ReportLoadingState();
    }

    if (state.status == ReportDetailStatus.error && state.progress == null) {
      return _buildErrorCard(context, strings, onRetry);
    }

    if (state.status == ReportDetailStatus.empty) {
      return const ReportEmptyState();
    }

    final progress = state.progress;
    if (progress == null) {
      return const ReportLoadingState();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Non-blocking error banner if reload failed while retaining stale data
        if (state.error != null) ...[
          _buildStaleErrorBanner(strings, onRetry),
          const SizedBox(height: AppSpacing.md),
        ],

        // ── Hero Period Summary Card ──
        ReportDetailPeriodSummaryCard(
          type: IbadahType.salah,
          period: periodState.period,
          progress: progress,
        ),
        const SizedBox(height: AppSpacing.md),

        // ── Link: View Full Salah History ──
        _buildFullSalahHistoryLink(context),
        const SizedBox(height: AppSpacing.md),

        // ── Statistics Section ──
        ReportDetailStatsSection(
          type: IbadahType.salah,
          progress: progress,
          series: state.series,
        ),
        const SizedBox(height: AppSpacing.md),

        // ── Progress Visualization Chart ──
        ReportDetailProgressChart(
          type: IbadahType.salah,
          period: periodState.period,
          progress: progress,
          series: state.series,
          today: periodState.range.anchor,
        ),
        const SizedBox(height: AppSpacing.md),

        // ── Activity History ──
        ReportDetailHistorySection(
          series: state.series,
          unit: progress.unit,
          period: periodState.period,
          today: periodState.range.anchor,
        ),
        const SizedBox(height: AppSpacing.md),

        // ── Motivational Quote Banner ──
        const ProgressQuoteBanner(),
      ],
    );
  }

  Widget _buildFullSalahHistoryLink(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.surfaceBorder,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => context.push(RouteNames.salahHistoryPath),
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: 14,
            ),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEBF5EE),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.history_rounded,
                      color: AppColors.primaryLight,
                      size: 20,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Full Salah Log & History',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.onSurfaceStrong,
                        ),
                      ),
                      Text(
                        'Review all logged prayers and qadha',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: AppColors.onSurfaceMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 14,
                  color: AppColors.onSurfaceMuted,
                ),
              ],
            ),
          ),
        ),
      ),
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
          color: AppColors.surfaceBorder,
          width: 1,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.cloud_off_rounded,
            size: 48,
            color: AppColors.onSurfaceMuted,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            strings.reportsErrorTitle,
            textAlign: TextAlign.center,
            style: GoogleFonts.playfairDisplay(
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
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          ElevatedButton(
            onPressed: () => onRetry(),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryLight,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(strings.reportsRetry),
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
        color: AppColors.errorBg,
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
}
