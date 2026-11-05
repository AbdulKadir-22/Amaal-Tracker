import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/providers.dart';
import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../constants/enums/gender.dart';
import '../../../home/presentation/providers/home_state_provider.dart';
import '../../../home/presentation/widgets/home_app_bar.dart';
import '../../../home/presentation/widgets/home_background.dart';
import '../../../home/presentation/widgets/home_sidebar.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/module_background.dart';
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

    HomeBackgroundMode bgMode = HomeBackgroundMode.defaultMode;
    if (homeState.isRamadanMode) {
      bgMode = HomeBackgroundMode.ramadan;
    } else if (isPeriodMode) {
      bgMode = HomeBackgroundMode.menstrual;
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      drawer: const HomeSidebar(),
      body: ModuleBackground(
        mode: bgMode,
        headerContent: Padding(
          padding: const EdgeInsets.only(top: 8.0, bottom: 8.0),
          child: Column(
            children: [
              // Top App Bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
                child: HomeAppBar(
                  isDark: true, // Always dark on the Dua background
                ),
              ),
              const SizedBox(height: 8),

              // Title, Subtitle & Date Pill Row
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: _buildHeaderRow(homeState, bgMode),
              ),
            ],
          ),
        ),
        bodyContent: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(
            16.0,
            20.0,
            16.0,
            AppSpacing.floatingNavBarContentPadding,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Tab Row (Overview, History, Calendar)
              _buildTabRow(),

              const SizedBox(height: 12),

              // Nafl Prayers Button
              Align(
                alignment: Alignment.centerRight,
                child: InkWell(
                  onTap: () => context.push(RouteNames.naflPrayersPath),
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFDCFCE7).withValues(alpha: 0.8),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: const Color(0xFF86EFAC),
                        width: 0.8,
                      ),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.spa_rounded,
                          size: 14,
                          color: Color(0xFF15803D),
                        ),
                        SizedBox(width: 4),
                        Text(
                          'Nafl Prayers',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF15803D),
                          ),
                        ),
                        SizedBox(width: 2),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 14,
                          color: Color(0xFF15803D),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),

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
                  Text(
                    "Today's Prayers",
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.onSurface,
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
                        color: AppColors.primaryMedium.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: AppColors.primaryLight.withValues(alpha: 0.25),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Icon(
                            Icons.notifications_active_outlined,
                            color: AppColors.primaryDark,
                            size: 13,
                          ),
                          SizedBox(width: 4),
                          Text(
                            'Salah Reminders',
                            style: TextStyle(
                              color: AppColors.primaryDark,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(width: 2),
                          Icon(
                            Icons.chevron_right_rounded,
                            color: AppColors.primaryDark,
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
    );
  }

  Widget _buildHeaderRow(HomeState homeState, HomeBackgroundMode bgMode) {
    final Color titleColor = bgMode != HomeBackgroundMode.defaultMode ? AppColors.textPrimary : Colors.white;
    final Color subtitleColor = bgMode == HomeBackgroundMode.menstrual
        ? MenstrualColors.menstrualTextPrimary
        : bgMode == HomeBackgroundMode.ramadan
            ? RamadanColors.textPrimary
            : const Color(0xFFD1FAE5);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Title & Subtitle
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Salah Overview',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: titleColor,
                  letterSpacing: 0.2,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Track your 5 daily prayers\nand strengthen your connection\nwith Allah. 💚',
                style: TextStyle(
                  fontSize: 12.5,
                  height: 1.35,
                  color: subtitleColor,
                ),
              ),
            ],
          ),
        ),

        // Date Pill
        _buildDatePill(homeState, bgMode),
      ],
    );
  }

  Widget _buildDatePill(HomeState homeState, HomeBackgroundMode bgMode) {
    Color bg = AppColors.surfaceCream;
    Color border = AppColors.goldBorder;
    Color hijriColor = AppColors.goldDark;
    Color gregColor = AppColors.onSurfaceMuted;
    Color iconColor = AppColors.goldDark;

    if (bgMode == HomeBackgroundMode.menstrual) {
      bg = MenstrualColors.menstrualCard;
      border = MenstrualColors.menstrualBorder;
      hijriColor = MenstrualColors.menstrualTextPrimary;
      gregColor = MenstrualColors.menstrualTextSecondary;
      iconColor = MenstrualColors.menstrual;
    } else if (bgMode == HomeBackgroundMode.ramadan) {
      bg = RamadanColors.cream;
      border = RamadanColors.goldBorder;
      hijriColor = RamadanColors.goldDark;
      gregColor = RamadanColors.textSecondary;
      iconColor = RamadanColors.accentGold;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: border,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.calendar_today_rounded,
            color: iconColor,
            size: 15,
          ),
          const SizedBox(width: 6),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                homeState.hijriDate,
                style: TextStyle(
                  color: hijriColor,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                homeState.gregorianDate,
                style: TextStyle(
                  color: gregColor,
                  fontSize: 9.5,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ],
      ),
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
