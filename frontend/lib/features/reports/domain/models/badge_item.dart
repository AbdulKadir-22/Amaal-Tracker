import 'package:flutter/foundation.dart';
import 'badge_definition.dart';

/// Evaluated badge state with progress and earned status.
@immutable
class BadgeItem {
  final BadgeDefinition definition;
  final bool isEarned;
  final int currentValue;
  final int threshold;
  final DateTime? earnedAt;

  const BadgeItem({
    required this.definition,
    this.isEarned = false,
    this.currentValue = 0,
    required this.threshold,
    this.earnedAt,
  });

  /// Clamped progress ratio between 0.0 and 1.0.
  double get progressRatio {
    if (isEarned) return 1.0;
    if (threshold <= 0) return 0.0;
    return (currentValue / threshold).clamp(0.0, 1.0);
  }

  /// Clamped progress percentage between 0.0 and 100.0.
  double get progressPercent => progressRatio * 100.0;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BadgeItem &&
          runtimeType == other.runtimeType &&
          definition == other.definition &&
          isEarned == other.isEarned &&
          currentValue == other.currentValue &&
          threshold == other.threshold &&
          earnedAt == other.earnedAt;

  @override
  int get hashCode =>
      definition.hashCode ^
      isEarned.hashCode ^
      currentValue.hashCode ^
      threshold.hashCode ^
      earnedAt.hashCode;
}
