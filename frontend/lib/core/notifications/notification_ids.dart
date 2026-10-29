/// Deterministic, non-colliding integer IDs for Android local notifications.
///
/// Guaranteed to fit safely inside 32-bit signed integers (0 .. 2,147,483,647):
/// - Salah IDs:        10,000,000 + (dateKey * 10) + prayerIndex
/// - Daily Report IDs: 20,000,000 + dateKey
/// - Zikr IDs:         30,000,000 + ((hash % 100,000) * 10) + weekday
/// - Test / System:    99,000,000 + id
class NotificationIds {
  static const int _salahBase = 10000000;
  static const int _reportBase = 20000000;
  static const int _zikrBase = 30000000;
  static const int testNotificationId = 99000001;

  /// Generates an integer date key in format `yyMMdd` (e.g. 261028 for 2026-10-28)
  /// keeping numbers compact.
  static int _compactDateKey(DateTime date) {
    final yy = date.year % 100;
    return (yy * 10000) + (date.month * 100) + date.day;
  }

  /// Unique notification ID for Salah prayer on a specific date.
  /// [prayerIndex]: 0: fajr, 1: dhuhr, 2: asr, 3: maghrib, 4: isha.
  static int forSalah(DateTime date, {int prayerIndex = 3}) {
    final key = _compactDateKey(date);
    return _salahBase + (key * 10) + (prayerIndex % 10);
  }

  /// Unique notification ID for Daily Report on a specific date.
  static int forReport(DateTime date) {
    final key = _compactDateKey(date);
    return _reportBase + key;
  }

  /// Unique notification ID for a Zikr reminder on a given weekday (1 = Monday .. 7 = Sunday).
  /// If [weekday] is 0, indicates a single daily recurring reminder.
  static int forZikr(String reminderId, int weekday) {
    final normalizedHash = (reminderId.hashCode & 0x7FFFFFFF) % 100000;
    return _zikrBase + (normalizedHash * 10) + (weekday % 10);
  }

  /// Extracts the date key if needed, or verifies id range.
  static bool isSalahId(int id) => id >= _salahBase && id < _reportBase;
  static bool isReportId(int id) => id >= _reportBase && id < _zikrBase;
  static bool isZikrId(int id) => id >= _zikrBase && id < 40000000;
}
