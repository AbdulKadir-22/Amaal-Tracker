import 'package:flutter/material.dart';
import 'badge_category.dart';

/// Evaluated milestone item for the Achievements screen.
@immutable
class MilestoneItem {
  final String id;
  final String title;
  final String? subtitle;
  final IconData icon;
  final bool isCompleted;
  final int currentValue;
  final int targetValue;
  final DateTime? completedAt;
  final BadgeCategory category;

  const MilestoneItem({
    required this.id,
    required this.title,
    this.subtitle,
    required this.icon,
    this.isCompleted = false,
    this.currentValue = 0,
    required this.targetValue,
    this.completedAt,
    required this.category,
  });

  /// Clamped progress ratio between 0.0 and 1.0.
  double get progressRatio {
    if (isCompleted) return 1.0;
    if (targetValue <= 0) return 0.0;
    return (currentValue / targetValue).clamp(0.0, 1.0);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MilestoneItem &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          title == other.title &&
          subtitle == other.subtitle &&
          icon == other.icon &&
          isCompleted == other.isCompleted &&
          currentValue == other.currentValue &&
          targetValue == other.targetValue &&
          completedAt == other.completedAt &&
          category == other.category;

  @override
  int get hashCode =>
      id.hashCode ^
      title.hashCode ^
      subtitle.hashCode ^
      icon.hashCode ^
      isCompleted.hashCode ^
      currentValue.hashCode ^
      targetValue.hashCode ^
      completedAt.hashCode ^
      category.hashCode;
}
