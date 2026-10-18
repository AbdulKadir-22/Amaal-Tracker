import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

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
import '../providers/achievements_provider.dart';
import '../widgets/achievements/achievements_streak_card.dart';
import '../widgets/achievements/badge_collection_sheet.dart';
import '../widgets/achievements/badge_detail_sheet.dart';
import '../widgets/achievements/badge_filter_chips.dart';
import '../widgets/achievements/badge_grid.dart';
import '../widgets/achievements/milestone_tile.dart';
import '../widgets/report_empty_state.dart';
import '../widgets/report_loading_state.dart';

/// Achievements Screen (Milestone 2 / Page 4 UI).
class AchievementsScreen extends ConsumerWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final homeState = ref.watch(homeStateProvider);
    final state = ref.watch(achievementsProvider);
    final notifier = ref.read(achievementsProvider.notifier);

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
          title: 'Achievements',
          subtitle: 'Celebrate your milestones and keep going towards a better you.',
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
                // ── 1. Progress Tab Bar (Shared) ──
                const ProgressTabBar(
                  selectedTab: ProgressTab.achievements,
                ),

                const SizedBox(height: AppSpacing.md),

                // In-flight progress bar when refreshing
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

                // State content handling
                switch (state.status) {
                  AchievementsStatus.loading => const ReportLoadingState(),
                  AchievementsStatus.error => ReportEmptyState(
                      title: 'Unable to Load Achievements',
                      message: state.error?.toString() ??
                          'An unexpected error occurred. Please try again.',
                    ),
                  AchievementsStatus.empty || AchievementsStatus.data =>
                    _buildAchievementsContent(context, ref, state),
                },
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAchievementsContent(
    BuildContext context,
    WidgetRef ref,
    AchievementsState state,
  ) {
    final data = state.data;
    final notifier = ref.read(achievementsProvider.notifier);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── 2. Streak Row Card ──
        AchievementsStreakCard(
          currentStreak: data.streak.currentStreak,
          longestStreak: data.streak.longestStreak,
        ),

        const SizedBox(height: 22),

        // ── 3. Badges Section ──
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Badges',
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.onSurface,
              ),
            ),
            InkWell(
              onTap: () => BadgeCollectionSheet.show(context, data.badges),
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                child: Row(
                  children: [
                    Text(
                      'View All',
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryMedium,
                      ),
                    ),
                    const SizedBox(width: 2),
                    const Icon(
                      Icons.chevron_right_rounded,
                      size: 16,
                      color: AppColors.primaryMedium,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        // Category Filter Chips
        BadgeFilterChips(
          selectedCategory: data.selectedCategory,
          onCategorySelected: notifier.setCategory,
        ),

        const SizedBox(height: 16),

        // Badges Grid (up to 8 on primary screen)
        BadgeGrid(
          badges: data.filteredBadges,
          maxItems: 8,
        ),

        const SizedBox(height: 24),

        // ── 4. Milestones Section ──
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Milestones',
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.onSurface,
              ),
            ),
            InkWell(
              onTap: () => _showAllMilestonesSheet(context, data),
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                child: Row(
                  children: [
                    Text(
                      'View All',
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryMedium,
                      ),
                    ),
                    const SizedBox(width: 2),
                    const Icon(
                      Icons.chevron_right_rounded,
                      size: 16,
                      color: AppColors.primaryMedium,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        // Milestones List (top 3 in primary view)
        ...data.milestones.take(3).map((m) {
          // Find matching badge to open detailed info
          final badge = data.badges.firstWhere(
            (b) => b.definition.id == m.id,
            orElse: () => data.badges.first,
          );

          return MilestoneTile(
            milestone: m,
            onTap: () => BadgeDetailSheet.show(context, badge),
          );
        }),

        const SizedBox(height: 16),

        // ── 5. Motivational Banner ──
        const ProgressQuoteBanner(
          quote: '"Progress may be slow, but every effort is seen by Allah."',
        ),

        const SizedBox(height: AppSpacing.lg),
      ],
    );
  }

  void _showAllMilestonesSheet(BuildContext context, dynamic data) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.8,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          builder: (context, scrollController) {
            return Container(
              decoration: const BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              child: Column(
                children: [
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceBorder,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'All Milestones',
                        style: GoogleFonts.inter(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: AppColors.onSurface,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                  const Divider(color: AppColors.surfaceBorder),
                  Expanded(
                    child: ListView.builder(
                      controller: scrollController,
                      physics: const BouncingScrollPhysics(),
                      itemCount: data.milestones.length,
                      itemBuilder: (context, index) {
                        final m = data.milestones[index];
                        final badge = data.badges.firstWhere(
                          (b) => b.definition.id == m.id,
                          orElse: () => data.badges.first,
                        );
                        return MilestoneTile(
                          milestone: m,
                          onTap: () => BadgeDetailSheet.show(context, badge),
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
