import 'package:flutter/foundation.dart';
import 'badge_category.dart';
import 'badge_item.dart';
import 'milestone_item.dart';
import 'overall_streak_result.dart';

/// Aggregated state container for the Achievements feature.
@immutable
class AchievementsData {
  final OverallStreakResult streak;
  final List<BadgeItem> badges;
  final List<MilestoneItem> milestones;
  final BadgeCategory selectedCategory;

  const AchievementsData({
    this.streak = const OverallStreakResult(),
    this.badges = const [],
    this.milestones = const [],
    this.selectedCategory = BadgeCategory.all,
  });

  /// Badges filtered by [selectedCategory].
  List<BadgeItem> get filteredBadges {
    if (selectedCategory == BadgeCategory.all) return badges;
    return badges
        .where((b) => b.definition.category == selectedCategory)
        .toList();
  }

  /// Total count of earned badges.
  int get earnedBadgeCount => badges.where((b) => b.isEarned).length;

  AchievementsData copyWith({
    OverallStreakResult? streak,
    List<BadgeItem>? badges,
    List<MilestoneItem>? milestones,
    BadgeCategory? selectedCategory,
  }) {
    return AchievementsData(
      streak: streak ?? this.streak,
      badges: badges ?? this.badges,
      milestones: milestones ?? this.milestones,
      selectedCategory: selectedCategory ?? this.selectedCategory,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AchievementsData &&
          runtimeType == other.runtimeType &&
          streak == other.streak &&
          listEquals(badges, other.badges) &&
          listEquals(milestones, other.milestones) &&
          selectedCategory == other.selectedCategory;

  @override
  int get hashCode =>
      streak.hashCode ^
      badges.hashCode ^
      milestones.hashCode ^
      selectedCategory.hashCode;
}
