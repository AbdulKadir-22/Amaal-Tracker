import 'package:flutter_test/flutter_test.dart';
import 'package:amaal_tracker/features/reports/domain/models/report_date_range.dart';
import 'package:amaal_tracker/features/reports/domain/models/report_period.dart';

void main() {
  group('ReportDateRange', () {
    test('daily range sets start, end, and anchor to same normalized date', () {
      final anchor = DateTime(2026, 10, 15, 14, 30);
      final range = ReportDateRange.forPeriod(ReportPeriod.daily, anchor);

      expect(range.start, equals(DateTime(2026, 10, 15)));
      expect(range.end, equals(DateTime(2026, 10, 15)));
      expect(range.anchor, equals(DateTime(2026, 10, 15)));
      expect(range.dayCount, equals(1));
      expect(range.days.toList(), equals([DateTime(2026, 10, 15)]));
    });

    test('weekly range creates Monday to Sunday week containing anchor', () {
      // 2026-10-15 is Thursday
      final anchor = DateTime(2026, 10, 15);
      final range = ReportDateRange.forPeriod(ReportPeriod.weekly, anchor);

      expect(range.start, equals(DateTime(2026, 10, 12))); // Monday
      expect(range.end, equals(DateTime(2026, 10, 18))); // Sunday
      expect(range.dayCount, equals(7));
      expect(range.days.length, equals(7));
      expect(range.days.first, equals(DateTime(2026, 10, 12)));
      expect(range.days.last, equals(DateTime(2026, 10, 18)));
    });

    test('weekly range works when anchor is Sunday or Monday', () {
      // Sunday anchor
      final sunday = DateTime(2026, 10, 18);
      final sundayRange = ReportDateRange.forPeriod(ReportPeriod.weekly, sunday);
      expect(sundayRange.start, equals(DateTime(2026, 10, 12)));
      expect(sundayRange.end, equals(DateTime(2026, 10, 18)));

      // Monday anchor
      final monday = DateTime(2026, 10, 12);
      final mondayRange = ReportDateRange.forPeriod(ReportPeriod.weekly, monday);
      expect(mondayRange.start, equals(DateTime(2026, 10, 12)));
      expect(mondayRange.end, equals(DateTime(2026, 10, 18)));
    });

    test('monthly range spans 1st to last day of month including leap years', () {
      // October: 31 days
      final octRange = ReportDateRange.forPeriod(ReportPeriod.monthly, DateTime(2026, 10, 15));
      expect(octRange.start, equals(DateTime(2026, 10, 1)));
      expect(octRange.end, equals(DateTime(2026, 10, 31)));
      expect(octRange.dayCount, equals(31));
      expect(octRange.days.length, equals(31));

      // February in leap year (2024 has 29 days)
      final leapFeb = ReportDateRange.forPeriod(ReportPeriod.monthly, DateTime(2024, 2, 10));
      expect(leapFeb.start, equals(DateTime(2024, 2, 1)));
      expect(leapFeb.end, equals(DateTime(2024, 2, 29)));
      expect(leapFeb.dayCount, equals(29));

      // February in non-leap year (2025 has 28 days)
      final normalFeb = ReportDateRange.forPeriod(ReportPeriod.monthly, DateTime(2025, 2, 10));
      expect(normalFeb.start, equals(DateTime(2025, 2, 1)));
      expect(normalFeb.end, equals(DateTime(2025, 2, 28)));
      expect(normalFeb.dayCount, equals(28));
    });

    test('yearly range spans Jan 1 to Dec 31', () {
      final yearRange = ReportDateRange.forPeriod(ReportPeriod.yearly, DateTime(2026, 5, 20));
      expect(yearRange.start, equals(DateTime(2026, 1, 1)));
      expect(yearRange.end, equals(DateTime(2026, 12, 31)));
      expect(yearRange.dayCount, equals(365));
      expect(yearRange.days.length, equals(365));
    });

    test('previous and next navigation handles calendar boundaries', () {
      // Month boundary: Jan 31 -> Feb
      final janRange = ReportDateRange.forPeriod(ReportPeriod.monthly, DateTime(2026, 1, 31));
      final nextFeb = janRange.next();
      expect(nextFeb.start, equals(DateTime(2026, 2, 1)));
      expect(nextFeb.end, equals(DateTime(2026, 2, 28)));

      final prevJan = nextFeb.previous();
      expect(prevJan.start, equals(DateTime(2026, 1, 1)));
      expect(prevJan.end, equals(DateTime(2026, 1, 31)));

      // Leap year boundary: Feb 29 (2024) -> Feb (2023)
      final leapRange = ReportDateRange.forPeriod(ReportPeriod.yearly, DateTime(2024, 2, 29));
      final prevYear = leapRange.previous();
      expect(prevYear.start, equals(DateTime(2023, 1, 1)));
      expect(prevYear.end, equals(DateTime(2023, 12, 31)));
      expect(prevYear.anchor, equals(DateTime(2023, 2, 28)));

      // Year boundary: Dec 31 -> Jan 1
      final decDaily = ReportDateRange.forPeriod(ReportPeriod.daily, DateTime(2025, 12, 31));
      final janDaily = decDaily.next();
      expect(janDaily.start, equals(DateTime(2026, 1, 1)));
      expect(janDaily.end, equals(DateTime(2026, 1, 1)));
    });

    test('canGoNext prevents navigation into future', () {
      final today = DateTime(2026, 10, 15);

      // Current daily range (today) cannot go next (tomorrow is future)
      final todayDaily = ReportDateRange.forPeriod(ReportPeriod.daily, today);
      expect(todayDaily.canGoNext(today: today), isFalse);

      // Yesterday daily range can go next
      final yesterdayDaily = todayDaily.previous();
      expect(yesterdayDaily.canGoNext(today: today), isTrue);

      // Current weekly range cannot go next (next week starts after today)
      final currentWeek = ReportDateRange.forPeriod(ReportPeriod.weekly, today);
      expect(currentWeek.canGoNext(today: today), isFalse);

      // Past weekly range can go next
      final lastWeek = currentWeek.previous();
      expect(lastWeek.canGoNext(today: today), isTrue);

      // Current monthly range cannot go next
      final currentMonth = ReportDateRange.forPeriod(ReportPeriod.monthly, today);
      expect(currentMonth.canGoNext(today: today), isFalse);

      // Past monthly range can go next
      final lastMonth = currentMonth.previous();
      expect(lastMonth.canGoNext(today: today), isTrue);
    });

    test('isCurrent and containsDate work accurately with injectable today', () {
      final today = DateTime(2026, 10, 15);
      final range = ReportDateRange.forPeriod(ReportPeriod.weekly, today);

      expect(range.isCurrent(today: today), isTrue);
      expect(range.containsDate(DateTime(2026, 10, 12)), isTrue);
      expect(range.containsDate(DateTime(2026, 10, 18)), isTrue);
      expect(range.containsDate(DateTime(2026, 10, 19)), isFalse);
      expect(range.containsDate(DateTime(2026, 10, 11)), isFalse);
    });

    test('DST-safe days generation matches dayCount', () {
      final range = ReportDateRange.forPeriod(ReportPeriod.monthly, DateTime(2026, 3, 15));
      final days = range.days.toList();
      expect(days.length, equals(range.dayCount));
      expect(days.first, equals(range.start));
      expect(days.last, equals(range.end));
    });

    test('value equality and hashCode', () {
      final r1 = ReportDateRange.forPeriod(ReportPeriod.daily, DateTime(2026, 10, 15));
      final r2 = ReportDateRange.forPeriod(ReportPeriod.daily, DateTime(2026, 10, 15));
      final r3 = ReportDateRange.forPeriod(ReportPeriod.daily, DateTime(2026, 10, 16));

      expect(r1, equals(r2));
      expect(r1.hashCode, equals(r2.hashCode));
      expect(r1, isNot(equals(r3)));
    });
  });
}
