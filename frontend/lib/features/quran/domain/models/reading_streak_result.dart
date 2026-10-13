class ReadingStreakResult {
  final int currentStreak;
  final int longestStreak;
  final bool hasReadToday;

  const ReadingStreakResult({
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.hasReadToday = false,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReadingStreakResult &&
          runtimeType == other.runtimeType &&
          currentStreak == other.currentStreak &&
          longestStreak == other.longestStreak &&
          hasReadToday == other.hasReadToday;

  @override
  int get hashCode =>
      currentStreak.hashCode ^ longestStreak.hashCode ^ hasReadToday.hashCode;
}
