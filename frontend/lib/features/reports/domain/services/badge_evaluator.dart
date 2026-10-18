import 'package:hijri/hijri_calendar.dart';
import '../models/achievements_data.dart';
import '../models/badge_category.dart';
import '../models/badge_definition.dart';
import '../models/badge_item.dart';
import '../models/daily_completion_stats.dart';
import '../models/ibadah_progress.dart';
import '../models/milestone_item.dart';
import '../models/overall_streak_result.dart';
import '../models/total_ibadah_stats.dart';
import 'badge_catalog.dart';

/// Pure evaluator that evaluates badge definitions against user history and metrics.
class BadgeEvaluator {
  const BadgeEvaluator();

  AchievementsData evaluate({
    required OverallStreakResult overallStreak,
    required TotalIbadahStats totals,
    required List<DailyCompletionStats> history,
    int salahStreak = 0,
    int dhikrStreak = 0,
    int quranStreak = 0,
    DateTime? referenceDate,
    BadgeCategory selectedCategory = BadgeCategory.all,
  }) {
    final now = referenceDate ?? DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    // Sort history chronologically ascending
    final sortedHistory = List<DailyCompletionStats>.from(history)
      ..sort((a, b) => a.date.compareTo(b.date));

    final badgeItems = <BadgeItem>[];

    for (final def in BadgeCatalog.allBadges) {
      int currentValue = 0;
      DateTime? earnedAt;

      switch (def.metricType) {
        case BadgeMetricType.overallStreak:
          currentValue = overallStreak.longestStreak > overallStreak.currentStreak
              ? overallStreak.longestStreak
              : overallStreak.currentStreak;
          if (currentValue >= def.threshold) {
            earnedAt = _findStreakEarnedDate(sortedHistory, def.threshold, today);
          }
          break;

        case BadgeMetricType.salahStreak:
          currentValue = salahStreak;
          if (currentValue >= def.threshold) {
            earnedAt = _findSalahStreakEarnedDate(sortedHistory, def.threshold, today);
          }
          break;

        case BadgeMetricType.salahCount:
          currentValue = totals.totalPrayers;
          if (currentValue >= def.threshold) {
            earnedAt = _findCumulativeEarnedDate(
              sortedHistory,
              def.threshold,
              (s) => s.byType[IbadahType.salah]?.completed ?? 0,
            );
          }
          break;

        case BadgeMetricType.quranPages:
        case BadgeMetricType.quranJuz:
        case BadgeMetricType.quranKhatm:
          currentValue = totals.totalQuranPages;
          if (currentValue >= def.threshold) {
            earnedAt = _findCumulativeEarnedDate(
              sortedHistory,
              def.threshold,
              (s) => s.byType[IbadahType.quran]?.completed ?? 0,
            );
          }
          break;

        case BadgeMetricType.dhikrCount:
          currentValue = totals.totalDhikrCount;
          if (currentValue >= def.threshold) {
            earnedAt = _findCumulativeEarnedDate(
              sortedHistory,
              def.threshold,
              (s) => s.byType[IbadahType.dhikr]?.completed ?? 0,
            );
          }
          break;

        case BadgeMetricType.dhikrStreak:
          currentValue = dhikrStreak;
          if (currentValue >= def.threshold) {
            earnedAt = _findDhikrStreakEarnedDate(sortedHistory, def.threshold, today);
          }
          break;

        case BadgeMetricType.ramadanGoals:
          final ramadanDay = _findRamadanQualifyingDay(sortedHistory);
          if (ramadanDay != null) {
            currentValue = 1;
            earnedAt = ramadanDay;
          } else {
            currentValue = 0;
          }
          break;
      }

      final isEarned = currentValue >= def.threshold;

      badgeItems.add(
        BadgeItem(
          definition: def,
          isEarned: isEarned,
          currentValue: currentValue,
          threshold: def.threshold,
          earnedAt: earnedAt,
        ),
      );
    }

    // ── Milestone generation & sorting ──
    final completedMilestones = <MilestoneItem>[];
    final inProgressMilestones = <MilestoneItem>[];

    for (final b in badgeItems) {
      final milestone = MilestoneItem(
        id: b.definition.id,
        title: b.definition.title,
        icon: b.definition.icon,
        isCompleted: b.isEarned,
        currentValue: b.currentValue,
        targetValue: b.threshold,
        completedAt: b.earnedAt,
        category: b.definition.category,
      );

      if (b.isEarned) {
        completedMilestones.add(milestone);
      } else {
        inProgressMilestones.add(milestone);
      }
    }

    // Sort completed newest first (nulls at end)
    completedMilestones.sort((a, b) {
      if (a.completedAt == null && b.completedAt == null) return 0;
      if (a.completedAt == null) return 1;
      if (b.completedAt == null) return -1;
      return b.completedAt!.compareTo(a.completedAt!);
    });

    // Sort in-progress closest to completion (highest progressRatio first)
    inProgressMilestones.sort((a, b) {
      return b.progressRatio.compareTo(a.progressRatio);
    });

    final allMilestones = [...completedMilestones, ...inProgressMilestones];

    return AchievementsData(
      streak: overallStreak,
      badges: badgeItems,
      milestones: allMilestones,
      selectedCategory: selectedCategory,
    );
  }

  DateTime? _findCumulativeEarnedDate(
    List<DailyCompletionStats> history,
    int threshold,
    int Function(DailyCompletionStats) extractor,
  ) {
    int runningSum = 0;
    for (final s in history) {
      runningSum += extractor(s);
      if (runningSum >= threshold) {
        return s.date;
      }
    }
    return null;
  }

  DateTime? _findStreakEarnedDate(
    List<DailyCompletionStats> history,
    int threshold,
    DateTime today,
  ) {
    int running = 0;
    for (final s in history) {
      if (s.date.isAfter(today)) break;
      if (s.countedTotal > 0 && s.completionPercent >= 100.0) {
        running++;
        if (running >= threshold) {
          return s.date;
        }
      } else if (s.countedTotal > 0) {
        running = 0;
      }
    }
    return null;
  }

  DateTime? _findSalahStreakEarnedDate(
    List<DailyCompletionStats> history,
    int threshold,
    DateTime today,
  ) {
    int running = 0;
    for (final s in history) {
      if (s.date.isAfter(today)) break;
      final salah = s.byType[IbadahType.salah];
      if (salah != null && salah.target > 0 && salah.completed >= salah.target) {
        running++;
        if (running >= threshold) {
          return s.date;
        }
      } else if (salah != null && salah.target > 0) {
        running = 0;
      }
    }
    return null;
  }

  DateTime? _findDhikrStreakEarnedDate(
    List<DailyCompletionStats> history,
    int threshold,
    DateTime today,
  ) {
    int running = 0;
    for (final s in history) {
      if (s.date.isAfter(today)) break;
      final dhikr = s.byType[IbadahType.dhikr];
      if (dhikr != null && dhikr.target > 0 && dhikr.completed >= dhikr.target) {
        running++;
        if (running >= threshold) {
          return s.date;
        }
      } else if (dhikr != null && dhikr.target > 0) {
        running = 0;
      }
    }
    return null;
  }

  DateTime? _findRamadanQualifyingDay(List<DailyCompletionStats> history) {
    for (final s in history) {
      if (s.countedTotal > 0 && s.completionPercent >= 100.0) {
        try {
          final hijri = HijriCalendar.fromDate(s.date);
          if (hijri.hMonth == 9) {
            return s.date;
          }
        } catch (_) {}
      }
    }
    return null;
  }
}
