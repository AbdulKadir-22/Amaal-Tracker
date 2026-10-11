class StreakStats {
  final int currentStreak;
  final int longestStreak;
  final int totalDaysCompleted;
  final int totalDaysTracked;
  final int completionRate;

  const StreakStats({
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.totalDaysCompleted = 0,
    this.totalDaysTracked = 0,
    this.completionRate = 0,
  });

  StreakStats copyWith({
    int? currentStreak,
    int? longestStreak,
    int? totalDaysCompleted,
    int? totalDaysTracked,
    int? completionRate,
  }) {
    return StreakStats(
      currentStreak: currentStreak ?? this.currentStreak,
      longestStreak: longestStreak ?? this.longestStreak,
      totalDaysCompleted: totalDaysCompleted ?? this.totalDaysCompleted,
      totalDaysTracked: totalDaysTracked ?? this.totalDaysTracked,
      completionRate: completionRate ?? this.completionRate,
    );
  }
}
