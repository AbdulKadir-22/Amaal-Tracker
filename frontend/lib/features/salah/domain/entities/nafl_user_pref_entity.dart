class NaflUserPrefEntity {
  final String prayerId;
  final bool isFavorite;
  final int? weeklyGoal; // 1-7 days per week

  const NaflUserPrefEntity({
    required this.prayerId,
    this.isFavorite = false,
    this.weeklyGoal,
  });

  NaflUserPrefEntity copyWith({
    String? prayerId,
    bool? isFavorite,
    int? weeklyGoal,
    bool clearWeeklyGoal = false,
  }) {
    return NaflUserPrefEntity(
      prayerId: prayerId ?? this.prayerId,
      isFavorite: isFavorite ?? this.isFavorite,
      weeklyGoal: clearWeeklyGoal ? null : (weeklyGoal ?? this.weeklyGoal),
    );
  }
}
