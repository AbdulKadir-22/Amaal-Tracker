import 'package:flutter/foundation.dart';

/// Aggregated streak result across all ibadah modules.
@immutable
class OverallStreakResult {
  /// Current unbroken streak of qualifying days ending today or yesterday.
  final int currentStreak;

  /// Longest contiguous streak of qualifying days all-time.
  final int longestStreak;

  const OverallStreakResult({
    this.currentStreak = 0,
    this.longestStreak = 0,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is OverallStreakResult &&
          runtimeType == other.runtimeType &&
          currentStreak == other.currentStreak &&
          longestStreak == other.longestStreak;

  @override
  int get hashCode => currentStreak.hashCode ^ longestStreak.hashCode;
}
