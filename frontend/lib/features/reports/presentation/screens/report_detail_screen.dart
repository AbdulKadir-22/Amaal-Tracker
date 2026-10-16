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
import '../../../home/presentation/providers/home_state_provider.dart';
import '../../../home/presentation/widgets/home_background.dart';
import '../../domain/models/ibadah_progress.dart';
import '../providers/report_detail_provider.dart';
import '../providers/report_period_provider.dart';
import '../utils/report_formatters.dart';
import '../widgets/detail/report_detail_header.dart';
import '../widgets/detail/report_detail_history_section.dart';
import '../widgets/detail/report_detail_period_summary_card.dart';
import '../widgets/detail/report_detail_progress_chart.dart';
import '../widgets/detail/report_detail_stats_section.dart';
import '../widgets/report_empty_state.dart';
import '../widgets/report_loading_state.dart';
import '../widgets/reports_date_navigator.dart';
import '../widgets/reports_period_selector.dart';

/// Report Detail Screen (Phase 5 UI).
///
/// Clean Architecture presentation screen providing drill-down visibility for a specific [IbadahType].
/// Features:
/// - Reuses shared [ModuleBackground] and theme resolution.
/// - Back navigation that preserves the active period and date range.
/// - Bound to the shared [reportPeriodProvider] with period selector and date navigator.
/// - Category hero summary card with circular completion ring and target breakdown.
/// - Responsive category-tailored 2x2 statistics grid.
/// - Interactive bucketed bar visualization or daily prayer/goal breakdown.
/// - Activity history with lazy building and expandable view.
/// - Category-relevant motivational reflection quote banner.
class ReportDetailScreen extends ConsumerWidget {
  final IbadahType type;

  const ReportDetailScreen({
    super.key,
    required this.type,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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

    final dateRangeStr = ReportFormatters.formatDateRange(periodState.range);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: ModuleBackground(
        mode: bgMode,
        headerContent: ReportDetailHeader(
          type: type,
          dateRange: dateRangeStr,
          onBackTap: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/reports');
            }
          },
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
                // ── 1. Period Selector (Daily | Weekly | Monthly | Yearly) ──
                ReportsPeriodSelector(
                  selectedPeriod: periodState.period,
                  onPeriodSelected: periodNotifier.setPeriod,
                ),

                const SizedBox(height: AppSpacing.xs),

                // ── 2. Date Navigator (< Date >) ──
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

                // ── 3. Main Status Switcher ──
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
    // 1. Initial Loading (no prior data)
    if (state.status == ReportDetailStatus.loading && state.progress == null) {
      return const ReportLoadingState();
    }

    // 2. Fatal Error (no prior data)
    if (state.status == ReportDetailStatus.error && state.progress == null) {
      return _buildErrorCard(context, strings, onRetry);
    }

    // 3. Empty Range (zero activity and zero target, e.g. Duas without history)
    if (state.status == ReportDetailStatus.empty ||
        (state.progress != null &&
            state.progress!.completed == 0 &&
            state.progress!.target == 0 &&
            state.series.every((p) => p.completed == 0 && p.target == 0))) {
      return const ReportEmptyState();
    }

    // 4. Populated Data (or stale data during reload)
    final progress = state.progress;
    if (progress == null) {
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

        // ── Hero Period Summary Card ──
        ReportDetailPeriodSummaryCard(
          type: type,
          period: periodState.period,
          progress: progress,
        ),

        const SizedBox(height: AppSpacing.md),

        // ── Statistics Section ──
        ReportDetailStatsSection(
          type: type,
          progress: progress,
          series: state.series,
        ),

        const SizedBox(height: AppSpacing.md),

        // ── Progress Visualization Chart ──
        ReportDetailProgressChart(
          type: type,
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

        // ── Motivational Banner ──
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
            decoration: const BoxDecoration(
              color: AppColors.errorBg,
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
