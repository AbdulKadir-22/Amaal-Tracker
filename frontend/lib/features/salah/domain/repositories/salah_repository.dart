import '../../data/models/daily_prayer_log.dart';
import '../../data/models/prayer_component_entry.dart';
import '../../data/models/prayer_entry.dart';
import '../../data/models/prayer_status.dart';
import '../entities/nafl_log_entity.dart';
import '../entities/nafl_prayer_entity.dart';
import '../entities/nafl_user_pref_entity.dart';
import '../models/streak_result.dart';

abstract class SalahRepository {
  /// Fetches or generates today's 5 [PrayerEntry] records.
  /// Uses [latitude] & [longitude] for `adhan` time calculation if provided.
  Future<List<PrayerEntry>> getTodayPrayers({
    double? latitude,
    double? longitude,
  });

  /// Retrieves a single [PrayerEntry] by composite ID (`yyyy-MM-dd_prayerType`).
  Future<PrayerEntry?> getPrayerEntry(String id);

  /// Updates status and components of a prayer entry.
  /// Marks [isDirty] = true and updates [updatedAt] to DateTime.now().
  /// Triggers automatic streak recomputation.
  Future<void> updatePrayerStatus(
    String id,
    PrayerStatus status, {
    List<PrayerComponentEntry>? components,
    bool? isReminderEnabled,
  });

  /// Retrieves daily prayer logs between [start] and [end] inclusive.
  Future<List<DailyPrayerLog>> getLogsInRange(DateTime start, DateTime end);

  /// Returns current streak state (current & longest streak).
  Future<StreakResult> getCurrentStreakState();

  /// Checks if period mode is currently active from MenstrualCycleModel.
  Future<bool> isTodayPeriodMode();

  // ── Nafl Prayers ──
  /// Returns the complete Nafl prayer catalog sorted by sortOrder.
  Future<List<NaflPrayerEntity>> getNaflCatalog();

  /// Returns a specific Nafl prayer by its slug ID.
  Future<NaflPrayerEntity?> getNaflPrayer(String id);

  /// Returns a log for a specific prayer on a specific dateKey (yyyy-MM-dd).
  Future<NaflLogEntity?> getNaflLog(String prayerId, String dateKey);

  /// Returns all logs for today, keyed by prayerId.
  Future<Map<String, NaflLogEntity>> getTodayNaflLogs(String dateKey);

  /// Logs or updates completion of a Nafl prayer on a given dateKey.
  Future<void> logNaflPrayer({
    required String prayerId,
    required String dateKey,
    required int rakat,
    String? note,
  });

  /// Removes today's log for a Nafl prayer.
  Future<void> removeNaflLog(String prayerId, String dateKey);

  /// Gets user preferences (favorite status and weekly goal) for a prayer.
  Future<NaflUserPrefEntity> getNaflUserPref(String prayerId);

  /// Toggles favorite status for a Nafl prayer.
  Future<void> toggleNaflFavorite(String prayerId);

  /// Sets or clears the weekly goal (1-7 days) for a Nafl prayer.
  Future<void> setNaflWeeklyGoal(String prayerId, int? goalDays);

  /// Returns a 7-element list of booleans representing Mon-Sun completion for the given week.
  Future<List<bool>> getNaflWeeklyProgress(String prayerId, DateTime weekDate);
}
