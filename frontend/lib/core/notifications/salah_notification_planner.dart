import 'package:adhan/adhan.dart';
import '../../features/home/data/models/menstrual_cycle_model.dart';
import 'notification_ids.dart';
import 'notification_payload.dart';

class ScheduledSalahEntry {
  final int notificationId;
  final DateTime prayerTime;
  final String title;
  final String body;
  final NotificationPayload payload;

  const ScheduledSalahEntry({
    required this.notificationId,
    required this.prayerTime,
    required this.title,
    required this.body,
    required this.payload,
  });
}

class SalahNotificationPlanner {
  /// Computes all 5 daily prayer times (Fajr, Dhuhr, Asr, Maghrib, Isha)
  /// for a rolling [windowDays] starting from [startDate].
  /// Skips past times on the first day, and skips exempt days if [menstrualModel] is active.
  List<ScheduledSalahEntry> planSalahWindow({
    required double latitude,
    required double longitude,
    required DateTime startDate,
    required DateTime currentTime,
    MenstrualCycleModel? menstrualModel,
    int windowDays = 14,
    Duration? utcOffset,
  }) {
    final coordinates = Coordinates(latitude, longitude);
    final params = CalculationMethod.muslim_world_league.getParameters();
    params.madhab = Madhab.shafi;

    final planned = <ScheduledSalahEntry>[];

    for (int i = 0; i < windowDays; i++) {
      final date = DateTime(startDate.year, startDate.month, startDate.day + i);

      // Check menstrual cycle exemption: if user is currently exempt, do not schedule
      if (_isDateExempt(date, menstrualModel)) {
        continue;
      }

      final prayerTimes = PrayerTimes(
        coordinates,
        DateComponents.from(date),
        params,
        utcOffset: utcOffset,
      );

      final prayers = [
        (
          index: 0,
          id: 'fajr',
          time: prayerTimes.fajr,
          title: 'Fajr Prayer Time',
          body: "Prayer is better than sleep. It's time for Fajr prayer.",
        ),
        (
          index: 1,
          id: 'dhuhr',
          time: prayerTimes.dhuhr,
          title: 'Dhuhr Prayer Time',
          body: "Pause your day and remember Allah. It's time for Dhuhr prayer.",
        ),
        (
          index: 2,
          id: 'asr',
          time: prayerTimes.asr,
          title: 'Asr Prayer Time',
          body: "Guard your prayers strictly. It's time for Asr prayer.",
        ),
        (
          index: 3,
          id: 'maghrib',
          time: prayerTimes.maghrib,
          title: 'Maghrib Prayer Time',
          body: "It's time for Maghrib prayer. Strengthen your connection with Allah.",
        ),
        (
          index: 4,
          id: 'isha',
          time: prayerTimes.isha,
          title: 'Isha Prayer Time',
          body: "End your day in worship. It's time for Isha prayer.",
        ),
      ];

      for (final prayer in prayers) {
        // Skip past times on current day
        if (prayer.time.isBefore(currentTime)) {
          continue;
        }

        final id = NotificationIds.forSalah(date, prayerIndex: prayer.index);
        planned.add(
          ScheduledSalahEntry(
            notificationId: id,
            prayerTime: prayer.time,
            title: prayer.title,
            body: prayer.body,
            payload: NotificationPayload(
              type: 'salah',
              route: '/namaz',
              entityId: prayer.id,
            ),
          ),
        );
      }
    }

    return planned;
  }

  /// Backward-compatible adapter for Maghrib-only calls
  List<ScheduledSalahEntry> planMaghribWindow({
    required double latitude,
    required double longitude,
    required DateTime startDate,
    required DateTime currentTime,
    MenstrualCycleModel? menstrualModel,
    int windowDays = 14,
    Duration? utcOffset,
  }) {
    return planSalahWindow(
      latitude: latitude,
      longitude: longitude,
      startDate: startDate,
      currentTime: currentTime,
      menstrualModel: menstrualModel,
      windowDays: windowDays,
      utcOffset: utcOffset,
    ).where((e) => e.payload.entityId == 'maghrib').toList();
  }

  bool _isDateExempt(DateTime date, MenstrualCycleModel? model) {
    if (model == null || !model.isActive) return false;
    final start = model.startDate;
    final end = model.expectedEndDate;
    if (start == null) return false;

    final normalizedDate = DateTime(date.year, date.month, date.day);
    final normalizedStart = DateTime(start.year, start.month, start.day);

    if (end != null) {
      final normalizedEnd = DateTime(end.year, end.month, end.day);
      return !normalizedDate.isBefore(normalizedStart) &&
          !normalizedDate.isAfter(normalizedEnd);
    } else {
      // Default cycle window of 7 days if expected end date is not set
      final defaultEnd = normalizedStart.add(const Duration(days: 7));
      return !normalizedDate.isBefore(normalizedStart) &&
          !normalizedDate.isAfter(defaultEnd);
    }
  }
}
