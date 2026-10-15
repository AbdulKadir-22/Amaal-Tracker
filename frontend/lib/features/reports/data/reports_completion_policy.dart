/// Constants and rules defining completion evaluation across Reports data layer.
abstract class ReportsCompletionPolicy {
  /// Daily target for Quran pages if not configured.
  static const int defaultQuranDailyPagesGoal = 20;

  /// Daily target for Dhikr count if not configured.
  static const int defaultDhikrDailyGoal = 500;

  /// Default daily goal for Duas if dua tracking is enabled.
  static const int defaultDuaDailyGoal = 5;

  /// Number of canonical fard prayers scheduled per day.
  static const int scheduledFardPrayersPerDay = 5;

  /// Number of Quran goal items per day counted in Day-Level summary items.
  static const int quranGoalItemsPerDay = 1;

  /// Number of Dhikr goal items per day counted in Day-Level summary items.
  static const int dhikrGoalItemsPerDay = 1;

  /// Canonical conversion factor for Quran: 15 ayahs approximately equals 1 Madani page.
  static const double ayahsPerPage = 15.0;
}
