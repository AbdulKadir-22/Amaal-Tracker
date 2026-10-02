import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/providers.dart';
import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../constants/enums/gender.dart';
import '../../../home/presentation/providers/home_state_provider.dart';
import '../../../home/presentation/widgets/home_background.dart';
import '../../data/models/daily_prayer_log.dart';
import '../../data/models/prayer_entry.dart';
import '../../data/models/prayer_status.dart';
import '../providers/salah_history_provider.dart';
import '../widgets/history_day_group.dart';
import '../widgets/history_filter_bar.dart';
import '../widgets/history_summary_stats_row.dart';

/// Prayer History Screen (Phase 4)
/// Displays filtered monthly prayer activities, summary metrics, and grouped day logs.
/// Tapping a missed prayer row navigates to Prayer Detail for retroactive Qadha marking.
class PrayerHistoryScreen extends ConsumerStatefulWidget {
  const PrayerHistoryScreen({super.key});

  @override
  ConsumerState<PrayerHistoryScreen> createState() => _PrayerHistoryScreenState();
}

class _PrayerHistoryScreenState extends ConsumerState<PrayerHistoryScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(salahHistoryNotifierProvider.notifier).refresh();
    });
  }

  @override
  Widget build(BuildContext context) {
    final historyState = ref.watch(salahHistoryNotifierProvider);
    final historyNotifier = ref.read(salahHistoryNotifierProvider.notifier);
    final homeState = ref.watch(homeStateProvider);

    final bool isPeriodMode = (homeState.gender == Gender.female &&
            homeState.isMenstrualModeActive);

    HomeBackgroundMode bgMode = HomeBackgroundMode.defaultMode;
    if (homeState.isRamadanMode) {
      bgMode = HomeBackgroundMode.ramadan;
    } else if (isPeriodMode) {
      bgMode = HomeBackgroundMode.menstrual;
    }

    final filteredLogs = _filterLogsAndEntries(historyState);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: HomeBackground(
        mode: bgMode,
        isScrollable: false,
        child: SafeArea(
            child: Column(
              children: [
                // Top App Bar
                _buildTopAppBar(context),

                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Filter Bar (3 Dropdowns)
                        HistoryFilterBar(
                          selectedMonth: historyState.selectedMonth,
                          selectedPrayerType: historyState.selectedPrayerType,
                          sortOrder: historyState.sortOrder,
                          onMonthChanged: historyNotifier.setSelectedMonth,
                          onPrayerTypeChanged: historyNotifier.setPrayerTypeFilter,
                          onSortOrderChanged: historyNotifier.setSortOrder,
                        ),

                        const SizedBox(height: 14),

                        // Segmented Tabs (All / Completed / Qadha)
                        _buildSegmentedTabs(historyState, historyNotifier),

                        const SizedBox(height: 14),

                        // Summary Stats Row
                        HistorySummaryStatsRow(
                          daysTracked: historyState.daysTracked,
                          prayersCompleted: historyState.prayersCompleted,
                          qadhaCount: historyState.qadhaCount,
                          bestStreakDays: historyState.bestStreakDays,
                        ),

                        const SizedBox(height: 16),

                        // Grouped Days Accordion List
                        if (historyState.isLoading)
                          const Center(
                            child: Padding(
                              padding: EdgeInsets.all(32.0),
                              child: CircularProgressIndicator(color: AppColors.accentGold),
                            ),
                          )
                        else if (filteredLogs.isEmpty)
                          _buildEmptyState()
                        else
                          ...filteredLogs.map(
                            (group) => HistoryDayGroup(
                              log: group.log,
                              entries: group.entries,
                              onEntryTap: (entry) async {
                                await context.pushNamed(
                                  RouteNames.salahDetail,
                                  pathParameters: {'salahName': entry.prayerType.name},
                                );
                                historyNotifier.refresh();
                              },
                            ),
                          ),

                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
      ),
    );
  }

  Widget _buildTopAppBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
      child: Row(
        children: [
          // Back Button
          GestureDetector(
            onTap: () => context.pop(),
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.12),
                border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
              ),
              child: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 18),
            ),
          ),

          const SizedBox(width: 12),

          // Title & Subtitle
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Prayer History',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                Text(
                  'Review your past prayer activities',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: Colors.white.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
          ),

          // Calendar Icon Button (Top Right)
          GestureDetector(
            onTap: () {
              context.pushNamed(RouteNames.salahCalendar);
            },
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.12),
                border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
              ),
              child: const Icon(Icons.calendar_month_rounded, color: Colors.white, size: 18),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSegmentedTabs(
    SalahHistoryState state,
    SalahHistoryNotifier notifier,
  ) {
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
            child: _SegmentTabItem(
              icon: Icons.grid_view_rounded,
              label: 'All',
              isSelected: state.selectedSegmentTab == 0,
              onTap: () => notifier.setSegmentTab(0),
            ),
          ),
          Expanded(
            child: _SegmentTabItem(
              icon: Icons.check_circle_outline_rounded,
              label: 'Completed',
              isSelected: state.selectedSegmentTab == 1,
              onTap: () => notifier.setSegmentTab(1),
            ),
          ),
          Expanded(
            child: _SegmentTabItem(
              icon: Icons.access_time_rounded,
              label: 'Qadha',
              isSelected: state.selectedSegmentTab == 2,
              onTap: () => notifier.setSegmentTab(2),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 48.0, horizontal: 24.0),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.calendar_today_rounded,
                color: Colors.white,
                size: 40,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'No History Found',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'No prayer records exist for the selected month or filters.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: Colors.white.withValues(alpha: 0.7),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<_DayGroupData> _filterLogsAndEntries(SalahHistoryState state) {
    final list = <_DayGroupData>[];

    final sortedLogs = List<DailyPrayerLog>.from(state.logs);
    if (state.sortOrder == SortOrder.newestFirst) {
      sortedLogs.sort((a, b) => b.date.compareTo(a.date));
    } else {
      sortedLogs.sort((a, b) => a.date.compareTo(b.date));
    }

    for (final log in sortedLogs) {
      final dayEntries = <PrayerEntry>[];
      for (final id in log.prayerEntryIds) {
        final entry = state.entriesMap[id];
        if (entry == null) continue;

        if (state.selectedPrayerType != null &&
            entry.prayerType != state.selectedPrayerType) {
          continue;
        }

        if (state.selectedSegmentTab == 1 &&
            entry.status != PrayerStatus.completed) {
          continue;
        }
        if (state.selectedSegmentTab == 2 &&
            entry.status != PrayerStatus.qadha) {
          continue;
        }

        dayEntries.add(entry);
      }

      if (dayEntries.isNotEmpty) {
        list.add(_DayGroupData(log: log, entries: dayEntries));
      }
    }

    return list;
  }
}

class _DayGroupData {
  final DailyPrayerLog log;
  final List<PrayerEntry> entries;

  _DayGroupData({required this.log, required this.entries});
}

class _SegmentTabItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _SegmentTabItem({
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
