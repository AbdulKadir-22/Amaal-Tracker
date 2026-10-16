import 'package:flutter/foundation.dart';
import 'recent_reading_day.dart';

/// Aggregated presentation data for the Quran section of the Quran & Dhikr dashboard.
@immutable
class QuranProgressSummary {
  final int pagesRead;
  final int pageTarget;
  final int pagesToday;
  final int currentStreak;
  final int juzCompleted;
  final int juzTotal;
  final List<RecentReadingDay> recentDays;
  final bool hasTarget;

  const QuranProgressSummary({
    required this.pagesRead,
    required this.pageTarget,
    required this.pagesToday,
    required this.currentStreak,
    required this.juzCompleted,
    this.juzTotal = 30,
    this.recentDays = const [],
    bool? hasTarget,
  }) : hasTarget = hasTarget ?? (pageTarget > 0);

  /// Completion ratio clamped between 0.0 and 1.0 for UI progress rings.
  double get ratio {
    if (!hasTarget || pageTarget <= 0) return 0.0;
    return (pagesRead / pageTarget).clamp(0.0, 1.0);
  }

  /// Completion percentage clamped between 0.0 and 100.0.
  double get percent {
    if (!hasTarget || pageTarget <= 0) return 0.0;
    return (pagesRead / pageTarget * 100.0).clamp(0.0, 100.0);
  }

  /// Clamped integer percentage (0 to 100).
  int get percentClamped => percent.round();

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is QuranProgressSummary &&
          runtimeType == other.runtimeType &&
          pagesRead == other.pagesRead &&
          pageTarget == other.pageTarget &&
          pagesToday == other.pagesToday &&
          currentStreak == other.currentStreak &&
          juzCompleted == other.juzCompleted &&
          juzTotal == other.juzTotal &&
          listEquals(recentDays, other.recentDays) &&
          hasTarget == other.hasTarget;

  @override
  int get hashCode =>
      pagesRead.hashCode ^
      pageTarget.hashCode ^
      pagesToday.hashCode ^
      currentStreak.hashCode ^
      juzCompleted.hashCode ^
      juzTotal.hashCode ^
      Object.hashAll(recentDays) ^
      hasTarget.hashCode;
}
