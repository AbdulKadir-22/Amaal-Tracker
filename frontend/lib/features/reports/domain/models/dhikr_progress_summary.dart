import 'package:flutter/foundation.dart';
import 'daily_dhikr_count.dart';

/// Aggregated presentation data for the Dhikr section of the Quran & Dhikr dashboard.
@immutable
class DhikrProgressSummary {
  final int countInPeriod;
  final int countTarget;
  final int todayCount;
  final int currentStreak;
  final int totalCount;
  final int dailyGoal;
  final List<DailyDhikrCount> last7Days;
  final bool hasTarget;

  const DhikrProgressSummary({
    required this.countInPeriod,
    required this.countTarget,
    required this.todayCount,
    required this.currentStreak,
    required this.totalCount,
    this.dailyGoal = 0,
    this.last7Days = const [],
    bool? hasTarget,
  }) : hasTarget = hasTarget ?? (countTarget > 0);

  /// Completion ratio clamped between 0.0 and 1.0 for UI progress rings.
  double get ratio {
    if (!hasTarget || countTarget <= 0) return 0.0;
    return (countInPeriod / countTarget).clamp(0.0, 1.0);
  }

  /// Completion percentage clamped between 0.0 and 100.0.
  double get percent {
    if (!hasTarget || countTarget <= 0) return 0.0;
    return (countInPeriod / countTarget * 100.0).clamp(0.0, 100.0);
  }

  /// Clamped integer percentage (0 to 100).
  int get percentClamped => percent.round();

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DhikrProgressSummary &&
          runtimeType == other.runtimeType &&
          countInPeriod == other.countInPeriod &&
          countTarget == other.countTarget &&
          todayCount == other.todayCount &&
          currentStreak == other.currentStreak &&
          totalCount == other.totalCount &&
          dailyGoal == other.dailyGoal &&
          listEquals(last7Days, other.last7Days) &&
          hasTarget == other.hasTarget;

  @override
  int get hashCode =>
      countInPeriod.hashCode ^
      countTarget.hashCode ^
      todayCount.hashCode ^
      currentStreak.hashCode ^
      totalCount.hashCode ^
      dailyGoal.hashCode ^
      Object.hashAll(last7Days) ^
      hasTarget.hashCode;
}
