import 'package:flutter_test/flutter_test.dart';
import 'package:amaal_tracker/core/notifications/salah_notification_planner.dart';
import 'package:amaal_tracker/features/home/data/models/menstrual_cycle_model.dart';

void main() {
  group('SalahNotificationPlanner Tests', () {
    final planner = SalahNotificationPlanner();
    // Use New Delhi offset (+05:30) so tests pass deterministically across all runner timezones (e.g. UTC on CI)
    const delhiUtcOffset = Duration(hours: 5, minutes: 30);

    test('Plans rolling window skipping past time today and respects coordinates', () {
      final startDate = DateTime(2026, 10, 28);
      // Current time is morning 10:00 AM (before Maghrib)
      final currentTime = DateTime(2026, 10, 28, 10, 0);

      final entries = planner.planMaghribWindow(
        latitude: 28.6139,
        longitude: 77.2090, // New Delhi
        startDate: startDate,
        currentTime: currentTime,
        windowDays: 14,
        utcOffset: delhiUtcOffset,
      );

      expect(entries.length, equals(14));
      expect(entries.first.title, equals('Maghrib Prayer Time'));
      expect(entries.first.prayerTime.hour, isIn([17, 18])); // Maghrib enters in evening
    });

    test('Skips today if Maghrib has already passed today', () {
      final startDate = DateTime(2026, 10, 28);
      // Current time is 11:30 PM (past Maghrib)
      final currentTime = DateTime(2026, 10, 28, 23, 30);

      final entries = planner.planMaghribWindow(
        latitude: 28.6139,
        longitude: 77.2090,
        startDate: startDate,
        currentTime: currentTime,
        windowDays: 14,
        utcOffset: delhiUtcOffset,
      );

      expect(entries.length, equals(13)); // Today skipped
      expect(entries.first.prayerTime.day, equals(29));
    });

    test('Skips exempt days when menstrual mode is active', () {
      final startDate = DateTime(2026, 10, 28);
      final currentTime = DateTime(2026, 10, 28, 10, 0);

      final menstrualCycle = MenstrualCycleModel(
        isActive: true,
        startDate: DateTime(2026, 10, 28),
        expectedEndDate: DateTime(2026, 10, 31),
      );

      final entries = planner.planMaghribWindow(
        latitude: 28.6139,
        longitude: 77.2090,
        startDate: startDate,
        currentTime: currentTime,
        menstrualModel: menstrualCycle,
        windowDays: 14,
        utcOffset: delhiUtcOffset,
      );

      // Exempt days 28, 29, 30, 31 are skipped (4 days skipped out of 14)
      expect(entries.length, equals(10));
      expect(entries.first.prayerTime.day, equals(1)); // Nov 1st
    });

    test('planSalahWindow plans all 5 prayers per day (70 total for 14 days from early morning)', () {
      final startDate = DateTime.utc(2026, 10, 28);
      // 03:00 AM: before Fajr
      final currentTime = DateTime.utc(2026, 10, 28, 3, 0);

      final entries = planner.planSalahWindow(
        latitude: 28.6139,
        longitude: 77.2090,
        startDate: startDate,
        currentTime: currentTime,
        windowDays: 14,
        utcOffset: delhiUtcOffset,
      );

      // 14 days * 5 prayers = 70 entries
      expect(entries.length, equals(70));
      final titles = entries.take(5).map((e) => e.title).toList();
      expect(
        titles,
        equals([
          'Fajr Prayer Time',
          'Dhuhr Prayer Time',
          'Asr Prayer Time',
          'Maghrib Prayer Time',
          'Isha Prayer Time',
        ]),
      );
    });

    test('planSalahWindow skips only past prayers for today', () {
      final startDate = DateTime.utc(2026, 10, 28);
      // 14:00 PM: Fajr and Dhuhr have passed, Asr, Maghrib, Isha remain for today
      final currentTime = DateTime.utc(2026, 10, 28, 14, 0);

      final entries = planner.planSalahWindow(
        latitude: 28.6139,
        longitude: 77.2090,
        startDate: startDate,
        currentTime: currentTime,
        windowDays: 14,
        utcOffset: delhiUtcOffset,
      );

      // 3 prayers for today + 13 days * 5 prayers = 3 + 65 = 68 entries
      expect(entries.length, equals(68));
      expect(entries.first.title, equals('Asr Prayer Time'));
    });
  });
}
