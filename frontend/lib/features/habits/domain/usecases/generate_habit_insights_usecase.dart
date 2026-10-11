import 'package:flutter/material.dart';
import '../entities/habit_entity.dart';
import '../entities/habit_log_entity.dart';
import '../enums/habit_log_status.dart';
import '../models/habit_insight.dart';
import '../models/habit_insight_type.dart';
import 'calculate_streak_stats_usecase.dart';

/// Generates prioritized behavioral and progress insights:
/// 1. Streak milestones / current streak
/// 2. Monthly consistency percentage
/// 3. Most active weekday (e.g. Friday 100% completion)
/// 4. Total completions this month
/// 5. Longest streak recognition
///
/// Returns translation keys and parameter maps so strings remain localized.
class GenerateHabitInsightsUsecase {
  final CalculateStreakStatsUsecase _streakStatsUsecase;

  const GenerateHabitInsightsUsecase({
    CalculateStreakStatsUsecase streakStatsUsecase =
        const CalculateStreakStatsUsecase(),
  }) : _streakStatsUsecase = streakStatsUsecase;

  List<HabitInsight> call({
    required List<HabitEntity> habits,
    required List<HabitLogEntity> logs,
    DateTime? referenceDate,
    bool isSingleHabit = false,
  }) {
    if (habits.isEmpty || logs.isEmpty) {
      return const [];
    }

    final now = referenceDate ?? DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final stats = _streakStatsUsecase(
      habits: habits,
      logs: logs,
      referenceDate: today,
    );

    final insights = <HabitInsight>[];

    // Filter logs for this month
    final monthStart = DateTime(today.year, today.month, 1);
    final monthLogs = logs.where((l) {
      final d = DateTime(l.date.year, l.date.month, l.date.day);
      return !d.isBefore(monthStart) && !d.isAfter(today);
    }).toList();

    // 1. Current Streak insight & Milestone recognition
    if (stats.currentStreak > 0) {
      // Check milestones
      final milestones = [100, 60, 30, 14, 7];
      final hitMilestone = milestones.cast<int?>().firstWhere(
        (m) => stats.currentStreak >= m!,
        orElse: () => null,
      );

      if (hitMilestone != null && stats.currentStreak == hitMilestone) {
        insights.add(
          HabitInsight(
            type: HabitInsightType.milestone,
            translationKey: 'habit_insight_milestone',
            params: {'days': stats.currentStreak},
            iconCodePoint: Icons.emoji_events_rounded.codePoint,
          ),
        );
      } else {
        insights.add(
          HabitInsight(
            type: HabitInsightType.streak,
            translationKey: 'habit_insight_streak',
            params: {'days': stats.currentStreak},
            iconCodePoint: Icons.local_fire_department_rounded.codePoint,
          ),
        );
      }
    }

    // 2. Consistency insight for the current month
    // Calculate elapsed days in the month
    final elapsedDays = today.day;
    if (elapsedDays > 0) {
      final completedThisMonth = monthLogs
          .where((l) => l.status == HabitLogStatus.completed)
          .length;
      final scheduledThisMonth = habits.length * elapsedDays;

      if (scheduledThisMonth > 0) {
        final consistencyPercent =
            ((completedThisMonth / scheduledThisMonth) * 100).round();
        if (consistencyPercent > 0) {
          insights.add(
            HabitInsight(
              type: HabitInsightType.consistency,
              translationKey: 'habit_insight_consistency',
              params: {'percent': consistencyPercent},
              iconCodePoint: Icons.insights_rounded.codePoint,
            ),
          );
        }
      }
    }

    // 3. Most Active Weekday over the last 90 days
    final ninetyDaysAgo = today.subtract(const Duration(days: 90));
    final recentLogs = logs.where((l) {
      final d = DateTime(l.date.year, l.date.month, l.date.day);
      return !d.isBefore(ninetyDaysAgo) && !d.isAfter(today);
    }).toList();

    if (recentLogs.length >= 3) {
      final weekdayTotal = <int, int>{}; // weekday -> count of scheduled logs
      final weekdayCompleted =
          <int, int>{}; // weekday -> count of completed logs

      for (final log in recentLogs) {
        final wd = log.date.weekday; // 1 = Monday, 7 = Sunday
        weekdayTotal[wd] = (weekdayTotal[wd] ?? 0) + 1;
        if (log.status == HabitLogStatus.completed) {
          weekdayCompleted[wd] = (weekdayCompleted[wd] ?? 0) + 1;
        }
      }

      int? bestWeekday;
      double bestRate = 0.0;
      for (final wd in weekdayTotal.keys) {
        final total = weekdayTotal[wd] ?? 0;
        final completed = weekdayCompleted[wd] ?? 0;
        if (total >= 2) {
          final rate = completed / total;
          if (rate > bestRate) {
            bestRate = rate;
            bestWeekday = wd;
          }
        }
      }

      if (bestWeekday != null && bestRate > 0.4) {
        const weekdayNames = [
          'Monday',
          'Tuesday',
          'Wednesday',
          'Thursday',
          'Friday',
          'Saturday',
          'Sunday',
        ];
        final dayName = weekdayNames[bestWeekday - 1];
        final ratePercent = (bestRate * 100).round();

        insights.add(
          HabitInsight(
            type: HabitInsightType.mostActiveDay,
            translationKey: 'habit_insight_most_active_day',
            params: {'day': dayName, 'percent': ratePercent},
            iconCodePoint: Icons.calendar_today_rounded.codePoint,
          ),
        );
      }
    }

    // 4. Total completions this month
    final completedCount = monthLogs
        .where((l) => l.status == HabitLogStatus.completed)
        .length;
    if (completedCount > 0) {
      insights.add(
        HabitInsight(
          type: HabitInsightType.totalCompletions,
          translationKey: isSingleHabit
              ? 'habit_insight_total_completions_single'
              : 'habit_insight_total_completions_multi',
          params: {'count': completedCount},
          iconCodePoint: Icons.check_circle_outline_rounded.codePoint,
        ),
      );
    }

    // 5. Longest streak insight if significant
    if (stats.longestStreak > stats.currentStreak && stats.longestStreak >= 7) {
      insights.add(
        HabitInsight(
          type: HabitInsightType.longestStreak,
          translationKey: 'habit_insight_longest_streak',
          params: {'days': stats.longestStreak},
          iconCodePoint: Icons.military_tech_rounded.codePoint,
        ),
      );
    }

    // Sort by priority and cap at 4-6
    return insights.take(5).toList();
  }
}
