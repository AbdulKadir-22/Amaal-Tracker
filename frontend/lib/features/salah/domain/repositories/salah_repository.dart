import '../../data/models/daily_prayer_log.dart';
import '../../data/models/prayer_component_entry.dart';
import '../../data/models/prayer_entry.dart';
import '../../data/models/prayer_status.dart';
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
}
