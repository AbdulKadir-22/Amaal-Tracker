import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../constants/enums/gender.dart';
import '../../../../core/widgets/module_background.dart';
import '../../../home/presentation/providers/home_state_provider.dart';
import '../../../home/presentation/widgets/home_background.dart';
import '../providers/habit_detail_provider.dart';
import '../utils/habit_theme.dart';
import '../widgets/habit_confirmation_dialog.dart';
import '../widgets/habit_details_header.dart';
import '../widgets/habit_linked_goal_card.dart';
import '../widgets/habit_quick_actions_row.dart';
import '../widgets/habit_reminder_tile.dart';
import '../widgets/habit_schedule_card.dart';
import '../widgets/habit_streak_card.dart';
import '../widgets/habit_weekly_progress_card.dart';

class HabitDetailsScreen extends ConsumerWidget {
  final String habitId;

  const HabitDetailsScreen({super.key, required this.habitId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailState = ref.watch(habitDetailProvider(habitId));
    final notifier = ref.read(habitDetailProvider(habitId).notifier);
    final homeState = ref.watch(homeStateProvider);

    HomeBackgroundMode bgMode = HomeBackgroundMode.defaultMode;
    if (homeState.isRamadanMode) {
      bgMode = HomeBackgroundMode.ramadan;
    } else if (homeState.gender == Gender.female &&
        homeState.isMenstrualModeActive) {
      bgMode = HomeBackgroundMode.menstrual;
    }

    final habitTheme = HabitTheme(bgMode);

    ref.listen<HabitDetailState>(habitDetailProvider(habitId), (
      previous,
      next,
    ) {
      if (next.errorMessage != null &&
          next.errorMessage != previous?.errorMessage) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.errorMessage!),
            backgroundColor: AppColors.error,
          ),
        );
        if (next.errorMessage == 'Habit not found') {
          context.pop();
        }
      }
    });

    final habit = detailState.habit;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: ModuleBackground(
        mode: bgMode,
        headerContent: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: 12.0,
          ),
          child: Row(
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
                  'Habit Details',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'PlayfairDisplay',
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              PopupMenuButton<String>(
                icon: const Icon(
                  Icons.more_horiz_rounded,
                  color: AppColors.textPrimary,
                  size: 24,
                ),
                color: AppColors.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                onSelected: (value) async {
                  if (value == 'edit') {
                    await context.push(
                      RouteNames.editHabitPath.replaceFirst(':id', habitId),
                    );
                    notifier.refresh();
                  } else if (value == 'archive') {
                    if (detailState.isArchived) {
                      await notifier.unarchiveHabit();
                    } else {
                      await notifier.archiveHabit();
                    }
                  } else if (value == 'delete') {
                    final confirm =
                        await HabitConfirmationDialog.showDeleteDialog(context);
                    if (confirm && context.mounted) {
                      await notifier.deleteHabit();
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Habit deleted'),
                            backgroundColor: AppColors.error,
                          ),
                        );
                        context.pop();
                      }
                    }
                  }
                },
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: const [
                        Icon(
                          Icons.edit_outlined,
                          size: 18,
                          color: AppColors.habitPrimary,
                        ),
                        SizedBox(width: 10),
                        Text('Edit', style: TextStyle(fontSize: 13.5)),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'archive',
                    child: Row(
                      children: [
                        Icon(
                          detailState.isArchived
                              ? Icons.unarchive_outlined
                              : Icons.archive_outlined,
                          size: 18,
                          color: AppColors.habitPrimary,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          detailState.isArchived ? 'Unarchive' : 'Archive',
                          style: const TextStyle(fontSize: 13.5),
                        ),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: const [
                        Icon(
                          Icons.delete_outline_rounded,
                          size: 18,
                          color: AppColors.error,
                        ),
                        SizedBox(width: 10),
                        Text(
                          'Delete',
                          style: TextStyle(
                            fontSize: 13.5,
                            color: AppColors.error,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        bodyContent: detailState.isLoading && habit == null
            ? const Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(
                    AppColors.habitPrimary,
                  ),
                ),
              )
            : habit == null
            ? const Center(child: Text('Habit not found'))
            : RefreshIndicator(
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
                      // ── 1. Header Card (Icon, Name, Chips, Description) ──
                      HabitDetailsHeader(habit: habit),

                      const SizedBox(height: AppSpacing.md),

                      // ── 2. Quick Action Row (Edit, History, Archive) ──
                      HabitQuickActionsRow(
                        isArchived: detailState.isArchived,
                        onEdit: () async {
                          await context.push(
                            RouteNames.editHabitPath.replaceFirst(
                              ':id',
                              habitId,
                            ),
                          );
                          notifier.refresh();
                        },
                        onHistory: () {
                          context.push(
                            RouteNames.habitHistoryPath.replaceFirst(
                              ':id',
                              habitId,
                            ),
                          );
                        },
                        onToggleArchive: () async {
                          if (detailState.isArchived) {
                            await notifier.unarchiveHabit();
                          } else {
                            await notifier.archiveHabit();
                          }
                        },
                      ),

                      const SizedBox(height: AppSpacing.md),

                      // ── 3. Progress Card (This Week) ──
                      HabitWeeklyProgressCard(
                        statusByDate: detailState.statusByDate,
                        weeklyCompleted: detailState.weeklyCompleted,
                        weeklyMissed: detailState.weeklyMissed,
                        weeklyCompletionPercent:
                            detailState.weeklyCompletionPercent,
                      ),

                      const SizedBox(height: AppSpacing.md),

                      // ── 4. Streak Card (Current + Longest) ──
                      HabitStreakCard(
                        currentStreak: detailState.currentStreak,
                        longestStreak: detailState.longestStreak,
                      ),

                      const SizedBox(height: AppSpacing.md),

                      // ── 5. Schedule Card (Frequency + Preferred Time) ──
                      HabitScheduleCard(habit: habit),

                      const SizedBox(height: AppSpacing.md),

                      // ── 6. Reminder Tile (Switch + Formatted Time) ──
                      HabitReminderTile(
                        habit: habit,
                        onToggle: notifier.setReminderEnabled,
                        onPickTime: () async {
                          final current = habit.reminderTime ?? DateTime.now();
                          final picked = await showTimePicker(
                            context: context,
                            initialTime: TimeOfDay(
                              hour: current.hour,
                              minute: current.minute,
                            ),
                          );
                          if (picked != null) {
                            final now = DateTime.now();
                            notifier.setReminderTime(
                              DateTime(
                                now.year,
                                now.month,
                                now.day,
                                picked.hour,
                                picked.minute,
                              ),
                            );
                          }
                        },
                      ),

                      // ── 7. Optional Linked Goal Card ──
                      if (habit.linkedGoalId != null &&
                          habit.linkedGoalId!.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.md),
                        HabitLinkedGoalCard(
                          goalTitle: 'Read 1 Juz of Quran daily',
                          progressText: '12 / 30 days',
                          progressPercent: 0.40,
                        ),
                      ],

                      const SizedBox(height: AppSpacing.lg),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}
