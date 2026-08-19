import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/providers.dart';
import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../constants/assets/image_assets.dart';
import '../../../../constants/enums/gender.dart';
import '../../../home/presentation/providers/home_state_provider.dart';
import '../../../home/presentation/widgets/home_app_bar.dart';
import '../../../home/presentation/widgets/home_sidebar.dart';
import '../../data/models/prayer_status.dart';
import '../widgets/prayer_row_tile.dart';
import '../widgets/salah_quick_actions_row.dart';
import '../widgets/salah_summary_card.dart';

/// Salah Overview Screen (Phase 2 UI)
/// Displays header background, app bar, date pill, 3-tab row (Overview, History, Calendar),
/// Today's Summary card, Today's Prayers list, and Quick Actions.
class SalahOverviewScreen extends ConsumerStatefulWidget {
  const SalahOverviewScreen({super.key});

  @override
  ConsumerState<SalahOverviewScreen> createState() => _SalahOverviewScreenState();
}

class _SalahOverviewScreenState extends ConsumerState<SalahOverviewScreen> {
  int _selectedTabIndex = 0; // 0: Overview, 1: History, 2: Calendar

  @override
  Widget build(BuildContext context) {
    final homeState = ref.watch(homeStateProvider);
    final salahState = ref.watch(salahStateNotifierProvider);

    // Period mode derivation
    final bool isPeriodMode = (homeState.gender == Gender.female &&
            homeState.isMenstrualModeActive) ||
        (salahState.todayPrayers.isNotEmpty &&
            salahState.todayPrayers.every((p) => p.status == PrayerStatus.exempted));

    // Summary counts
    int completedCount = 0;
    int inProgressCount = 0;
    int missedCount = 0;

    for (final p in salahState.todayPrayers) {
      if (p.status == PrayerStatus.completed) {
        completedCount++;
      } else if (p.status == PrayerStatus.inProgress) {
        inProgressCount++;
      } else if (p.status == PrayerStatus.missed) {
        missedCount++;
      }
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      drawer: const HomeSidebar(),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // ── 1. Background image with fallback color ──
          Positioned.fill(
            child: Image.asset(
              ImageAssets.mainBg,
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
              errorBuilder: (context, error, stackTrace) => Container(
                color: AppColors.primaryDark,
              ),
            ),
          ),

          // ── 2. Scrollable Body Content ──
          SafeArea(
            child: Column(
              children: [
                // Top App Bar
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
                  child: HomeAppBar(),
                ),

                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Title, Subtitle & Date Pill Row
                        _buildHeaderRow(homeState),

                        const SizedBox(height: 16),

                        // Tab Row (Overview, History, Calendar)
                        _buildTabRow(),

                        const SizedBox(height: 16),

                        // Today's Summary Card
                        SalahSummaryCard(
                          completedCount: completedCount,
                          inProgressCount: inProgressCount,
                          missedCount: missedCount,
                          totalCount: 5,
                          isPeriodMode: isPeriodMode,
                        ),

                        const SizedBox(height: 20),

                        // Today's Prayers Section Header
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              "Today's Prayers",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),

                            // Reminders pill button
                            InkWell(
                              onTap: () => context.push(RouteNames.notificationsPath),
                              borderRadius: BorderRadius.circular(20),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.25),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: const [
                                    Icon(
                                      Icons.notifications_active_outlined,
                                      color: Colors.white,
                                      size: 13,
                                    ),
                                    SizedBox(width: 4),
                                    Text(
                                      'Salah Reminders',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    SizedBox(width: 2),
                                    Icon(
                                      Icons.chevron_right_rounded,
                                      color: Colors.white,
                                      size: 14,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),

                        // Today's Prayers List
                        if (salahState.isLoading)
                          const Center(
                            child: Padding(
                              padding: EdgeInsets.all(24.0),
                              child: CircularProgressIndicator(color: AppColors.accentGold),
                            ),
                          )
                        else
                          ...salahState.todayPrayers.map(
                            (entry) => PrayerRowTile(
                              entry: entry,
                              isPeriodModeOverride: isPeriodMode,
                              onTap: () => _navigateToDetail(entry.prayerType.name),
                              onActionTap: () => _navigateToDetail(entry.prayerType.name),
                            ),
                          ),

                        const SizedBox(height: 16),

                        // Quick Actions Row
                        SalahQuickActionsRow(
                          onQadhaTap: () => _navigateToDetail('Qadha'),
                          onDuaTap: () => context.push(RouteNames.duaPath),
                          onQuranTap: () => context.push(RouteNames.quranPath),
                          onNoteTap: () => context.push(RouteNames.selfReflectionPath),
                        ),

                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderRow(HomeState homeState) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Title & Subtitle
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text(
                'Salah Overview',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  letterSpacing: 0.2,
                ),
              ),
              SizedBox(height: 4),
              Text(
                'Track your 5 daily prayers\nand strengthen your connection\nwith Allah. 💚',
                style: TextStyle(
                  fontSize: 12.5,
                  height: 1.35,
                  color: Color(0xFFD1FAE5),
                ),
              ),
            ],
          ),
        ),

        // Date Pill
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.25),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppColors.accentGold.withValues(alpha: 0.35),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.calendar_today_rounded,
                color: AppColors.accentGold,
                size: 15,
              ),
              const SizedBox(width: 6),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    homeState.hijriDate,
                    style: const TextStyle(
                      color: AppColors.accentGold,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    homeState.gregorianDate,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.8),
                      fontSize: 9.5,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 4),
              Icon(
                Icons.chevron_right_rounded,
                color: Colors.white.withValues(alpha: 0.7),
                size: 16,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTabRow() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0C000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: _TabItem(
              icon: Icons.fact_check_outlined,
              label: 'Overview',
              isSelected: _selectedTabIndex == 0,
              onTap: () => setState(() => _selectedTabIndex = 0),
            ),
          ),
          Expanded(
            child: _TabItem(
              icon: Icons.history_rounded,
              label: 'History',
              isSelected: _selectedTabIndex == 1,
              onTap: () {
                context.pushNamed(RouteNames.salahHistory);
              },
            ),
          ),
          Expanded(
            child: _TabItem(
              icon: Icons.calendar_month_outlined,
              label: 'Calendar',
              isSelected: _selectedTabIndex == 2,
              onTap: () {
                context.pushNamed(RouteNames.salahCalendar);
              },
            ),
          ),
        ],
      ),
    );
  }

  void _navigateToDetail(String salahName) {
    context.pushNamed(
      RouteNames.salahDetail,
      pathParameters: {'salahName': salahName},
    );
  }
}

class _TabItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _TabItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = isSelected ? const Color(0xFF16A34A) : const Color(0xFF6B7280);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: isSelected
            ? const BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: Color(0xFF16A34A),
                    width: 3,
                  ),
                ),
              )
            : null,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 16),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
