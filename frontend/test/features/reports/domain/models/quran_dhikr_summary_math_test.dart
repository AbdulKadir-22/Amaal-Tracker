import 'package:flutter_test/flutter_test.dart';
import 'package:amaal_tracker/features/reports/domain/models/dhikr_progress_summary.dart';
import 'package:amaal_tracker/features/reports/domain/models/quran_progress_summary.dart';
import 'package:amaal_tracker/features/reports/domain/models/recent_reading_day.dart';

void main() {
  group('QuranProgressSummary Math Tests', () {
    test('ratio correctly computed and clamped between 0.0 and 1.0', () {
      const summary = QuranProgressSummary(
        pagesRead: 120,
        pageTarget: 200,
        pagesToday: 5,
        currentStreak: 8,
        juzCompleted: 2,
      );

      expect(summary.ratio, closeTo(0.6, 0.001));
      expect(summary.percentClamped, 60);
    });

    test('clamping ratio when pagesRead exceeds target', () {
      const summary = QuranProgressSummary(
        pagesRead: 250,
        pageTarget: 200,
        pagesToday: 20,
        currentStreak: 10,
        juzCompleted: 5,
      );

      expect(summary.ratio, 1.0);
      expect(summary.percentClamped, 100);
      expect(summary.pagesRead, 250); // raw numbers preserved!
    });

    test('no-goal set defaults ratio and percent to 0 without division by zero', () {
      const summary = QuranProgressSummary(
        pagesRead: 15,
        pageTarget: 0,
        pagesToday: 15,
        currentStreak: 1,
        juzCompleted: 0,
      );

      expect(summary.ratio, 0.0);
      expect(summary.percentClamped, 0);
      expect(summary.pagesRead, 15);
    });
  });

  group('DhikrProgressSummary Math Tests', () {
    test('ratio and clamped percentage calculations', () {
      const summary = DhikrProgressSummary(
        countInPeriod: 720,
        countTarget: 1000,
        todayCount: 200,
        currentStreak: 12,
        totalCount: 5320,
      );

      expect(summary.ratio, closeTo(0.72, 0.001));
      expect(summary.percentClamped, 72);
      expect(summary.totalCount, 5320);
    });

    test('zero count target safely returns 0 ratio', () {
      const summary = DhikrProgressSummary(
        countInPeriod: 300,
        countTarget: 0,
        todayCount: 50,
        currentStreak: 5,
        totalCount: 1500,
      );

      expect(summary.ratio, 0.0);
      expect(summary.percentClamped, 0);
    });
  });

  group('RecentReadingDay State Classification Tests', () {
    final fixedToday = DateTime(2025, 5, 10);

    test('marks today correctly', () {
      final todayDay = RecentReadingDay.fromToday(
        date: DateTime(2025, 5, 10),
        pages: 5,
        goalMet: true,
        today: fixedToday,
      );

      expect(todayDay.isToday, isTrue);
      expect(todayDay.isPast, isFalse);
      expect(todayDay.isFuture, isFalse);
    });

    test('marks past day correctly', () {
      final pastDay = RecentReadingDay.fromToday(
        date: DateTime(2025, 5, 8),
        pages: 0,
        goalMet: false,
        today: fixedToday,
      );

      expect(pastDay.isToday, isFalse);
      expect(pastDay.isPast, isTrue);
      expect(pastDay.isFuture, isFalse);
    });

    test('marks future day correctly', () {
      final futureDay = RecentReadingDay.fromToday(
        date: DateTime(2025, 5, 12),
        pages: 0,
        goalMet: false,
        today: fixedToday,
      );

      expect(futureDay.isToday, isFalse);
      expect(futureDay.isPast, isFalse);
      expect(futureDay.isFuture, isTrue);
    });
  });
}
