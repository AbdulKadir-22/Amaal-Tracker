import 'package:flutter/material.dart';
import 'badge_category.dart';

/// Metrics tracked by badges.
enum BadgeMetricType {
  salahStreak,
  salahCount,
  quranPages,
  quranJuz,
  quranKhatm,
  dhikrCount,
  dhikrStreak,
  overallStreak,
  ramadanGoals,
}

/// Static catalog definition of a badge.
@immutable
class BadgeDefinition {
  /// Unique identifier (e.g. 'salah_streak_7').
  final String id;

  /// Badge category.
  final BadgeCategory category;

  /// Display title shown under the badge (e.g. '7 Days', '50 Pages', '1000', '1 Juz').
  final String displayTitle;

  /// Category subtitle shown under the badge (e.g. 'Salah', 'Quran', 'Dhikr', 'Streak', 'Special').
  final String displayCategory;

  /// Full descriptive title (e.g. 'Maintain a 7-day Salah streak').
  final String title;

  /// Detailed requirement explanation.
  final String description;

  /// Icon representing the badge.
  final IconData icon;

  /// The underlying metric evaluated.
  final BadgeMetricType metricType;

  /// Numeric threshold to unlock this badge.
  final int threshold;

  const BadgeDefinition({
    required this.id,
    required this.category,
    required this.displayTitle,
    required this.displayCategory,
    required this.title,
    required this.description,
    required this.icon,
    required this.metricType,
    required this.threshold,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BadgeDefinition &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
