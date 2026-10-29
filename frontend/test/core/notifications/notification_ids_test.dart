import 'package:flutter_test/flutter_test.dart';
import 'package:amaal_tracker/core/notifications/notification_ids.dart';

void main() {
  group('NotificationIds Tests', () {
    test('Ensures zero collision between Salah, Report, and Zikr IDs across 1,000 dates and reminders', () {
      final generatedIds = <int>{};
      final startDate = DateTime(2026, 1, 1);

      // Generate 1,000 Salah IDs (fajr to isha across dates)
      for (int i = 0; i < 200; i++) {
        final d = startDate.add(Duration(days: i));
        for (int p = 0; p < 5; p++) {
          final id = NotificationIds.forSalah(d, prayerIndex: p);
          expect(NotificationIds.isSalahId(id), isTrue);
          expect(id, greaterThanOrEqualTo(0));
          expect(id, lessThan(2147483647)); // 32-bit int safe
          final added = generatedIds.add(id);
          expect(added, isTrue, reason: 'Duplicate Salah ID encountered: $id');
        }
      }

      // Generate 200 Daily Report IDs
      for (int i = 0; i < 200; i++) {
        final d = startDate.add(Duration(days: i));
        final id = NotificationIds.forReport(d);
        expect(NotificationIds.isReportId(id), isTrue);
        expect(id, greaterThanOrEqualTo(0));
        expect(id, lessThan(2147483647));
        final added = generatedIds.add(id);
        expect(added, isTrue, reason: 'Duplicate Report ID encountered: $id');
      }

      // Generate 1,000 Zikr IDs across various reminders and weekdays (0..7)
      for (int r = 1; r <= 150; r++) {
        final remId = 'zikr_reminder_uuid_$r';
        for (int w = 0; w <= 7; w++) {
          final id = NotificationIds.forZikr(remId, w);
          expect(NotificationIds.isZikrId(id), isTrue);
          expect(id, greaterThanOrEqualTo(0));
          expect(id, lessThan(2147483647));
          final added = generatedIds.add(id);
          expect(added, isTrue, reason: 'Duplicate Zikr ID encountered: $id');
        }
      }

      expect(generatedIds.length, equals(1000 + 200 + (150 * 8)));
    });
  });
}
