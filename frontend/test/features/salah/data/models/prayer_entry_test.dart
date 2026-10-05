import 'package:amaal_tracker/features/salah/data/models/prayer_entry.dart';
import 'package:amaal_tracker/features/salah/data/models/prayer_status.dart';
import 'package:amaal_tracker/features/salah/data/models/prayer_type.dart';
import 'package:flutter_test/flutter_test.dart';

PrayerEntry _entry(PrayerStatus status) => PrayerEntry(
      id: '2026-10-02_fajr',
      date: DateTime(2026, 10, 2),
      prayerType: PrayerType.fajr,
      status: status,
      scheduledTime: DateTime(2026, 10, 2, 5, 12),
      updatedAt: DateTime(2026, 10, 2, 5, 12),
    );

void main() {
  group('PrayerEntry.isPerformed', () {
    test('counts a prayer offered on time', () {
      expect(_entry(PrayerStatus.completed).isPerformed, isTrue);
    });

    test('counts a prayer made up later (qadha)', () {
      expect(_entry(PrayerStatus.qadha).isPerformed, isTrue);
    });

    test('does not count pending, missed or exempt prayers', () {
      for (final status in [
        PrayerStatus.notStarted,
        PrayerStatus.inProgress,
        PrayerStatus.missed,
        PrayerStatus.exempted,
      ]) {
        expect(
          _entry(status).isPerformed,
          isFalse,
          reason: '$status must not count toward daily progress',
        );
      }
    });
  });
}
