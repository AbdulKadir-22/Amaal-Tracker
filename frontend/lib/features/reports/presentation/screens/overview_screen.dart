import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../constants/enums/gender.dart';
import '../../../../core/widgets/module_background.dart';
import '../../../../core/widgets/progress_quote_banner.dart';
import '../../../../core/widgets/progress_section_header.dart';
import '../../../../core/widgets/progress_tab_bar.dart';
import '../../../home/presentation/providers/home_state_provider.dart';
import '../../../home/presentation/widgets/home_background.dart';
import '../../../home/presentation/widgets/home_sidebar.dart';
import '../providers/overview_provider.dart';
import '../widgets/overview/overall_progress_card.dart';
import '../widgets/overview/overview_ibadah_progress_card.dart';
import '../widgets/overview/this_week_card.dart';

/// Progress Overview Screen (Page 1 / Progress Landing).
///
/// Houses:
/// 1. Overall Progress Card (today completion ring, streak, all-time totals)
/// 2. This Week Card (7-day strip, completed / partial / empty statuses)
/// 3. Ibadah Progress Card (4 rows: Salah, Quran, Dhikr, Habits)
/// 4. Motivational Quote Banner
class OverviewScreen extends ConsumerWidget {
  const OverviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final homeState = ref.watch(homeStateProvider);
    final state = ref.watch(overviewProvider);
    final notifier = ref.read(overviewProvider.notifier);

    // Dynamic background mode resolution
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
          title: 'Progress',
          subtitle: 'Your journey, one step at a time.',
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
                // ── 1. Progress Tab Bar (Overview selected) ──
                const ProgressTabBar(
                  selectedTab: ProgressTab.overview,
                ),
                const SizedBox(height: AppSpacing.md),

                // In-flight progress bar when refreshing
                if (state.isLoading && state.summary != null)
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

                if (state.isLoading && state.summary == null)
                  const SizedBox(
                    height: 360,
                    child: Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primaryLight,
                      ),
                    ),
                  )
                else if (state.errorMessage != null && state.summary == null)
                  _buildErrorState(context, state.errorMessage!, notifier)
                else if (state.summary != null) ...[
                  // 1. Overall Progress Card
                  OverallProgressCard(summary: state.summary!),
                  const SizedBox(height: AppSpacing.md),

                  // 2. This Week Card
                  ThisWeekCard(summary: state.summary!),
                  const SizedBox(height: AppSpacing.md),

                  // 3. Ibadah Progress Card
                  OverviewIbadahProgressCard(
                    progressList: state.summary!.thisWeekIbadahProgress,
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // 4. Motivational Quote Banner
                  const ProgressQuoteBanner(
                    quote: 'Small steps lead to lasting change.',
                  ),
                ],

                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildErrorState(
    BuildContext context,
    String error,
    OverviewNotifier notifier,
  ) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_rounded,
              size: 48,
              color: AppColors.onSurfaceMuted,
            ),
            const SizedBox(height: 12),
            const Text(
              'Unable to load progress',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.onSurfaceStrong,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              error,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.onSurfaceMuted,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: notifier.refresh,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryLight,
                foregroundColor: Colors.white,
              ),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
