import 'package:flutter/foundation.dart';

/// Aggregated all-time totals across all tracked ibadah categories.
@immutable
class TotalIbadahStats {
  /// All-time count of completed ibadah items (sum of daily completed items).
  final int totalCompleted;

  /// All-time total completed fard prayers.
  final int totalPrayers;

  /// All-time total Quran pages read.
  final int totalQuranPages;

  /// All-time total Dhikr count recited.
  final int totalDhikrCount;

  /// All-time total habit completions.
  final int totalHabits;

  const TotalIbadahStats({
    this.totalCompleted = 0,
    this.totalPrayers = 0,
    this.totalQuranPages = 0,
    this.totalDhikrCount = 0,
    this.totalHabits = 0,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TotalIbadahStats &&
          runtimeType == other.runtimeType &&
          totalCompleted == other.totalCompleted &&
          totalPrayers == other.totalPrayers &&
          totalQuranPages == other.totalQuranPages &&
          totalDhikrCount == other.totalDhikrCount &&
          totalHabits == other.totalHabits;

  @override
  int get hashCode =>
      totalCompleted.hashCode ^
      totalPrayers.hashCode ^
      totalQuranPages.hashCode ^
      totalDhikrCount.hashCode ^
      totalHabits.hashCode;
}
