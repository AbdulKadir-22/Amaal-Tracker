import 'package:flutter/foundation.dart';
import 'badge_item.dart';
import 'share_options.dart';

/// Data rendered on the shareable card.
@immutable
class ShareCardData {
  final String periodLabel;
  final String salahText;
  final String quranPagesText;
  final String dhikrCountText;
  final String habitsText;
  final int currentStreak;
  final int longestStreak;
  final List<BadgeItem> earnedBadges;
  final ShareOptions options;

  const ShareCardData({
    this.periodLabel = 'This Week',
    this.salahText = '0 / 0',
    this.quranPagesText = '0',
    this.dhikrCountText = '0',
    this.habitsText = '0 / 0',
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.earnedBadges = const [],
    this.options = const ShareOptions(),
  });

  List<BadgeItem> get recentBadges => earnedBadges.take(3).toList();
  int get totalBadgesCount => earnedBadges.length;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ShareCardData &&
          runtimeType == other.runtimeType &&
          periodLabel == other.periodLabel &&
          salahText == other.salahText &&
          quranPagesText == other.quranPagesText &&
          dhikrCountText == other.dhikrCountText &&
          habitsText == other.habitsText &&
          currentStreak == other.currentStreak &&
          longestStreak == other.longestStreak &&
          listEquals(earnedBadges, other.earnedBadges) &&
          options == other.options;

  @override
  int get hashCode =>
      periodLabel.hashCode ^
      salahText.hashCode ^
      quranPagesText.hashCode ^
      dhikrCountText.hashCode ^
      habitsText.hashCode ^
      currentStreak.hashCode ^
      longestStreak.hashCode ^
      earnedBadges.hashCode ^
      options.hashCode;
}
