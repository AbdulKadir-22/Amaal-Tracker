import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/providers.dart';
import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../constants/assets/image_assets.dart';
import '../../data/models/daily_prayer_log.dart';
import '../../data/models/prayer_type.dart';
import '../providers/salah_calendar_provider.dart';
import '../widgets/calendar_grid.dart';
import '../widgets/calendar_legend_row.dart';
import '../widgets/monthly_summary_card.dart';
import '../widgets/period_mode_banner.dart';
import '../widgets/selected_day_detail_card.dart';

/// Monthly Calendar Screen (Phase 5)
/// Visual overview of daily prayer performance across the month.
/// Supports both 4-status standard and 5-status Period Mode override views.
class MonthlyCalendarScreen extends ConsumerStatefulWidget {
  const MonthlyCalendarScreen({super.key});

  @override
  ConsumerState<MonthlyCalendarScreen> createState() => _MonthlyCalendarScreenState();
}

class _MonthlyCalendarScreenState extends ConsumerState<MonthlyCalendarScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(salahCalendarNotifierProvider.notifier).refresh();
    });
  }

  @override
  Widget build(BuildContext context) {
    final calendarState = ref.watch(salahCalendarNotifierProvider);
    final calendarNotifier = ref.read(salahCalendarNotifierProvider.notifier);
    final salahState = ref.watch(salahStateNotifierProvider);

    final bool hasPeriodDays = calendarState.periodModeDays > 0;
    final int daysInMonth = DateTime(
      calendarState.selectedMonth.year,
      calendarState.selectedMonth.month + 1,
      0,
    ).day;

    DailyPrayerLog? selectedDayLog;
    for (final log in calendarState.logs) {
      if (log.date.year == calendarState.selectedDate.year &&
          log.date.month == calendarState.selectedDate.month &&
          log.date.day == calendarState.selectedDate.day) {
        selectedDayLog = log;
        break;
      }
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // ── 1. Background Image ──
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

          // ── 2. Content ──
          SafeArea(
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
                        // Filter & Legend Row
                        _buildFilterAndLegendRow(calendarState, calendarNotifier, hasPeriodDays),

                        const SizedBox(height: 12),

                        // Period Mode Banner (Conditional)
                        if (hasPeriodDays && !calendarState.isPeriodBannerDismissed)
                          PeriodModeBanner(
                            onDismiss: calendarNotifier.dismissPeriodBanner,
                          ),

                        // Calendar Grid
                        CalendarGrid(
                          selectedMonth: calendarState.selectedMonth,
                          selectedDate: calendarState.selectedDate,
                          selectedPrayerType: calendarState.selectedPrayerType,
                          logs: calendarState.logs,
                          entriesMap: calendarState.entriesMap,
                          onDaySelected: calendarNotifier.setSelectedDate,
                        ),

                        const SizedBox(height: 16),

                        // Selected Day Detail Card
                        SelectedDayDetailCard(
                          date: calendarState.selectedDate,
                          log: selectedDayLog,
                          entriesMap: calendarState.entriesMap,
                          onPrayerTap: (entry) async {
                            await context.pushNamed(
                              RouteNames.salahDetail,
                              pathParameters: {'salahName': entry.prayerType.name},
                            );
                            calendarNotifier.refresh();
                          },
                        ),

                        const SizedBox(height: 16),

                        // Monthly Summary Card
                        MonthlySummaryCard(
                          selectedMonth: calendarState.selectedMonth,
                          daysCompleted: calendarState.daysCompleted,
                          daysPartial: calendarState.daysPartial,
                          daysMissed: calendarState.daysMissed,
                          periodModeDays: calendarState.periodModeDays,
                          noDataDays: calendarState.noDataDays,
                          totalDaysInMonth: daysInMonth,
                          currentStreak: salahState.streakResult.currentStreak,
                          longestStreak: salahState.streakResult.longestStreak,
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
                  'Monthly Calendar',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                Text(
                  'Overview of your daily prayer activities',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: Colors.white.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
          ),

          // Insights Button Top Right
          GestureDetector(
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Salah Insights feature coming soon!'),
                  duration: Duration(seconds: 2),
                ),
              );
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: Colors.white.withValues(alpha: 0.15),
                border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Icon(Icons.analytics_outlined, color: Colors.white, size: 14),
                  SizedBox(width: 5),
                  Text(
                    'Insights',
                    style: TextStyle(
                      fontSize: 11.5,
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

  Widget _buildFilterAndLegendRow(
    SalahCalendarState state,
    SalahCalendarNotifier notifier,
    bool hasPeriodDays,
  ) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: [
          // 1. Month Selector Pill
          _buildMonthDropdown(context, state, notifier),

          const SizedBox(width: 8),

          // 2. Prayer Type Filter Pill
          _buildPrayerTypeDropdown(context, state, notifier),

          const SizedBox(width: 12),

          // 3. Legend Row
          CalendarLegendRow(hasPeriodDays: hasPeriodDays),
        ],
      ),
    );
  }

  Widget _buildMonthDropdown(
    BuildContext context,
    SalahCalendarState state,
    SalahCalendarNotifier notifier,
  ) {
    final months = _generateRecentMonths();

    return PopupMenuButton<DateTime>(
      initialValue: state.selectedMonth,
      onSelected: notifier.setSelectedMonth,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      itemBuilder: (context) => months
          .map(
            (m) => PopupMenuItem<DateTime>(
              value: m,
              child: Text(_formatMonthYear(m)),
            ),
          )
          .toList(),
      child: _buildFilterPill(
        icon: Icons.calendar_today_rounded,
        label: _formatMonthYear(state.selectedMonth),
      ),
    );
  }

  Widget _buildPrayerTypeDropdown(
    BuildContext context,
    SalahCalendarState state,
    SalahCalendarNotifier notifier,
  ) {
    final label = state.selectedPrayerType == null
        ? 'All Prayers'
        : _getPrayerTypeName(state.selectedPrayerType!);

    return PopupMenuButton<PrayerType?>(
      initialValue: state.selectedPrayerType,
      onSelected: notifier.setPrayerTypeFilter,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      itemBuilder: (context) => [
        const PopupMenuItem<PrayerType?>(
          value: null,
          child: Text('All Prayers'),
        ),
        ...PrayerType.values.map(
          (t) => PopupMenuItem<PrayerType?>(
            value: t,
            child: Text(_getPrayerTypeName(t)),
          ),
        ),
      ],
      child: _buildFilterPill(
        icon: Icons.filter_list_rounded,
        label: label,
      ),
    );
  }

  Widget _buildFilterPill({
    required IconData icon,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFFE5E7EB),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.primaryDark),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: AppColors.primaryDark,
            ),
          ),
          const SizedBox(width: 4),
          const Icon(
            Icons.keyboard_arrow_down_rounded,
            size: 16,
            color: Color(0xFF6B7280),
          ),
        ],
      ),
    );
  }

  List<DateTime> _generateRecentMonths() {
    final now = DateTime.now();
    final list = <DateTime>[];
    for (int i = 0; i < 12; i++) {
      list.add(DateTime(now.year, now.month - i, 1));
    }
    return list;
  }

  String _formatMonthYear(DateTime dt) {
    const monthNames = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${monthNames[dt.month - 1]} ${dt.year}';
  }

  String _getPrayerTypeName(PrayerType type) {
    switch (type) {
      case PrayerType.fajr:
        return 'Fajr';
      case PrayerType.dhuhr:
        return 'Dhuhr';
      case PrayerType.asr:
        return 'Asr';
      case PrayerType.maghrib:
        return 'Maghrib';
      case PrayerType.isha:
        return 'Isha';
    }
  }
}
