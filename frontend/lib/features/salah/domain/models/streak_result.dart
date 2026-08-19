class StreakResult {
  final int currentStreak;
  final int longestStreak;

  const StreakResult({
    required this.currentStreak,
    required this.longestStreak,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StreakResult &&
          runtimeType == other.runtimeType &&
          currentStreak == other.currentStreak &&
          longestStreak == other.longestStreak;

  @override
  int get hashCode => currentStreak.hashCode ^ longestStreak.hashCode;

  @override
  String toString() =>
      'StreakResult(currentStreak: $currentStreak, longestStreak: $longestStreak)';
}
