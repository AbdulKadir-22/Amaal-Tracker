import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../constants/enums/gender.dart';
import '../../../../core/widgets/module_background.dart';
import '../../../home/presentation/providers/home_state_provider.dart';
import '../../../home/presentation/widgets/home_background.dart';
import '../providers/habit_history_provider.dart';
import '../utils/habit_theme.dart';
import '../widgets/habit_history_activity_row.dart';
import '../widgets/habit_history_calendar_grid.dart';
import '../widgets/habit_history_day_details_sheet.dart';
import '../widgets/habit_history_legend_row.dart';
import '../widgets/habit_history_month_selector.dart';
import '../widgets/habit_history_summary_row.dart';

class HabitHistoryScreen extends ConsumerWidget {
  final String habitId;

  const HabitHistoryScreen({super.key, required this.habitId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyState = ref.watch(habitHistoryProvider(habitId));
    final notifier = ref.read(habitHistoryProvider(habitId).notifier);
    final homeState = ref.watch(homeStateProvider);

    HomeBackgroundMode bgMode = HomeBackgroundMode.defaultMode;
    if (homeState.isRamadanMode) {
      bgMode = HomeBackgroundMode.ramadan;
    } else if (homeState.gender == Gender.female &&
        homeState.isMenstrualModeActive) {
      bgMode = HomeBackgroundMode.menstrual;
    }

    final habitTheme = HabitTheme(bgMode);
    final habit = historyState.habit;

    final now = DateTime.now();
    final canGoNext =
        historyState.selectedMonth.year < now.year ||
        (historyState.selectedMonth.year == now.year &&
            historyState.selectedMonth.month < now.month);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: ModuleBackground(
        mode: bgMode,
        headerContent: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: 12.0,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Top Action Row: Back Button, Title, Overflow
              Row(
                children: [
                  IconButton(
                    onPressed: () => context.pop(),
                    icon: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: AppColors.textPrimary,
                      size: 20,
                    ),
                  ),
                  const Expanded(
                    child: Text(
                      'Habit History',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'PlayfairDisplay',
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 48), // Balance spacing
                ],
              ),

              if (habit != null) ...[
                const SizedBox(height: 4),
                // Habit Selector Pill matching Screenshot 04
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.25),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        IconData(
                          habit.iconCodePoint,
                          fontFamily: 'MaterialIcons',
                        ),
                        size: 16,
                        color: AppColors.accentGold,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        habit.name,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 18,
                        color: Colors.white,
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        bodyContent: RefreshIndicator(
          color: habitTheme.primaryAccent,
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
                // ── 1. Month Selector ──
                HabitHistoryMonthSelector(
                  selectedMonth: historyState.selectedMonth,
                  onPrevious: notifier.previousMonth,
                  onNext: notifier.nextMonth,
                  canGoNext: canGoNext,
                ),

                const SizedBox(height: AppSpacing.md),

                // ── 2. Calendar Grid (7 columns) ──
                HabitHistoryCalendarGrid(
                  selectedMonth: historyState.selectedMonth,
                  statusByDay: historyState.statusByDay,
                  onDayTapped: (dayNum) {
                    final status = historyState.statusByDay[dayNum];
                    if (status == null) return;
                    final date = DateTime(
                      historyState.selectedMonth.year,
                      historyState.selectedMonth.month,
                      dayNum,
                    );
                    showModalBottomSheet(
                      context: context,
                      backgroundColor: AppColors.surface,
                      shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(20),
                        ),
                      ),
                      builder: (ctx) => HabitHistoryDayDetailsSheet(
                        date: date,
                        status: status,
                      ),
                    );
                  },
                ),

                const SizedBox(height: AppSpacing.sm + 4),

                // ── 3. Color Legend Row ──
                const HabitHistoryLegendRow(),

                const SizedBox(height: AppSpacing.md),

                // ── 4. Monthly Summary Row ──
                HabitHistorySummaryRow(
                  completed: historyState.monthCompleted,
                  missed: historyState.monthMissed,
                  skipped: historyState.monthSkipped,
                  completionPercent: historyState.monthCompletionPercent,
                ),

                const SizedBox(height: AppSpacing.lg),

                // ── 5. Recent Activity Section ──
                const Text(
                  'Recent Activity',
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.onSurface,
                  ),
                ),

                const SizedBox(height: AppSpacing.sm + 4),

                if (historyState.recentActivity.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.lg,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: RamadanColors.border, width: 1),
                    ),
                    child: const Center(
                      child: Text(
                        'No history yet. Complete this habit to start tracking.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12.5,
                          color: AppColors.onSurfaceMuted,
                        ),
                      ),
                    ),
                  )
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    padding: EdgeInsets.zero,
                    itemCount: historyState.recentActivity.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: AppSpacing.sm),
                    itemBuilder: (context, index) {
                      final log = historyState.recentActivity[index];
                      return HabitHistoryActivityRow(
                        log: log,
                        onTap: () {
                          showModalBottomSheet(
                            context: context,
                            backgroundColor: AppColors.surface,
                            shape: const RoundedRectangleBorder(
                              borderRadius: BorderRadius.vertical(
                                top: Radius.circular(20),
                              ),
                            ),
                            builder: (ctx) => HabitHistoryDayDetailsSheet(
                              date: log.date,
                              status: log.status,
                              timestamp: log.timestamp,
                            ),
                          );
                        },
                      );
                    },
                  ),

                const SizedBox(height: AppSpacing.lg),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
