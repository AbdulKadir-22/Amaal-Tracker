import 'package:flutter_test/flutter_test.dart';

import 'package:amaal_tracker/app/localization/app_strings_localized.dart';
import 'package:amaal_tracker/constants/enums/app_language.dart';
import 'package:amaal_tracker/features/reports/domain/models/ibadah_progress.dart';
import 'package:amaal_tracker/features/reports/domain/models/report_period.dart';
import 'package:amaal_tracker/features/reports/presentation/providers/report_detail_provider.dart';
import 'package:amaal_tracker/features/reports/presentation/utils/report_detail_formatters.dart';

void main() {
  final strings = LocalizedStrings.of(AppLanguage.english);
  final fixedToday = DateTime(2025, 5, 2);

  group('ReportDetailFormatters Tests', () {
    final sampleSeries = [
      IbadahDailyPoint(
        date: DateTime(2025, 5, 1),
        completed: 4,
        target: 5,
        percent: 80.0,
      ),
      IbadahDailyPoint(
        date: DateTime(2025, 5, 2),
        completed: 5,
        target: 5,
        percent: 100.0,
      ),
      IbadahDailyPoint(
        date: DateTime(2025, 5, 3),
        completed: 0,
        target: 5,
        percent: 0.0,
      ),
      IbadahDailyPoint(
        date: DateTime(2025, 5, 4),
        completed: 6,
        target: 5,
        percent: 120.0,
      ),
    ];

    test('totalCompleted sums all completed items', () {
      expect(ReportDetailFormatters.totalCompleted(sampleSeries), equals(15));
      expect(ReportDetailFormatters.totalCompleted([]), equals(0));
    });

    test('totalTarget sums all target items', () {
      expect(ReportDetailFormatters.totalTarget(sampleSeries), equals(20));
      expect(ReportDetailFormatters.totalTarget([]), equals(0));
    });

    test('totalMissed calculates positive deficiencies only', () {
      // Day 1: 5 - 4 = 1 missed
      // Day 2: 5 - 5 = 0 missed
      // Day 3: 5 - 0 = 5 missed
      // Day 4: 5 - 6 = 0 missed (overachieved)
      // Total missed = 1 + 0 + 5 + 0 = 6
      expect(ReportDetailFormatters.totalMissed(sampleSeries), equals(6));
      expect(ReportDetailFormatters.totalMissed([]), equals(0));
    });

    test('daysWithActivity counts days with completed > 0', () {
      expect(ReportDetailFormatters.daysWithActivity(sampleSeries), equals(3));
      expect(ReportDetailFormatters.daysWithActivity([]), equals(0));
    });

    test('daysGoalMet counts days with target > 0 and completed >= target', () {
      // Day 2 (5 >= 5) and Day 4 (6 >= 5) = 2 days
      expect(ReportDetailFormatters.daysGoalMet(sampleSeries), equals(2));
      expect(ReportDetailFormatters.daysGoalMet([]), equals(0));
    });

    test('bestDayCount returns highest completed count in series', () {
      expect(ReportDetailFormatters.bestDayCount(sampleSeries), equals(6));
      expect(ReportDetailFormatters.bestDayCount([]), equals(0));
    });

    test('averagePerActiveDay divides total by active days with zero-division safety', () {
      // Total 15 / 3 active days = 5.0
      expect(ReportDetailFormatters.averagePerActiveDay(sampleSeries), equals(5.0));

      final emptySeries = <IbadahDailyPoint>[
        IbadahDailyPoint(
          date: DateTime(2025, 5, 1),
          completed: 0,
          target: 5,
          percent: 0.0,
        ),
      ];
      expect(ReportDetailFormatters.averagePerActiveDay(emptySeries), equals(0.0));
      expect(ReportDetailFormatters.averagePerActiveDay([]), equals(0.0));
    });

    test('dailyAverage divides total by series length with zero-division safety', () {
      // Total 15 / 4 days = 3.75
      expect(ReportDetailFormatters.dailyAverage(sampleSeries), equals(3.75));
      expect(ReportDetailFormatters.dailyAverage([]), equals(0.0));
    });

    test('perfectDays matches daysGoalMet', () {
      expect(ReportDetailFormatters.perfectDays(sampleSeries), equals(2));
    });

    test('resolveCategoryTitle formats localized title for all categories', () {
      expect(
        ReportDetailFormatters.resolveCategoryTitle(IbadahType.salah, strings),
        contains('Salah'),
      );
      expect(
        ReportDetailFormatters.resolveCategoryTitle(IbadahType.quran, strings),
        contains('Quran'),
      );
      expect(
        ReportDetailFormatters.resolveCategoryTitle(IbadahType.dhikr, strings),
        contains('Dhikr'),
      );
      expect(
        ReportDetailFormatters.resolveCategoryTitle(IbadahType.duas, strings),
        contains('Duas'),
      );
      expect(
        ReportDetailFormatters.resolveCategoryTitle(IbadahType.habits, strings),
        contains('Habits'),
      );
    });

    test('resolvePeriodSummaryTitle adapts to active period', () {
      expect(
        ReportDetailFormatters.resolvePeriodSummaryTitle(IbadahType.salah, ReportPeriod.daily, strings),
        equals(strings.todayProgress),
      );
      expect(
        ReportDetailFormatters.resolvePeriodSummaryTitle(IbadahType.salah, ReportPeriod.weekly, strings),
        equals(strings.thisWeekProgress),
      );
      expect(
        ReportDetailFormatters.resolvePeriodSummaryTitle(IbadahType.salah, ReportPeriod.monthly, strings),
        equals(strings.thisMonthProgress),
      );
      expect(
        ReportDetailFormatters.resolvePeriodSummaryTitle(IbadahType.salah, ReportPeriod.yearly, strings),
        equals(strings.thisYearProgress),
      );
    });

    test('formatUnit resolves localized unit strings', () {
      expect(ReportDetailFormatters.formatUnit(IbadahUnit.prayers, strings), equals('prayers'));
      expect(ReportDetailFormatters.formatUnit(IbadahUnit.pages, strings), equals('pages'));
      expect(ReportDetailFormatters.formatUnit(IbadahUnit.count, strings), equals('count'));
      expect(ReportDetailFormatters.formatUnit(IbadahUnit.duas, strings), equals('duas'));
      expect(ReportDetailFormatters.formatUnit(IbadahUnit.habits, strings), equals('habits'));
    });

    test('formatHistoryDate formats Today when date matches anchor', () {
      expect(
        ReportDetailFormatters.formatHistoryDate(fixedToday, fixedToday, strings),
        equals('Today'),
      );
      expect(
        ReportDetailFormatters.formatHistoryDate(DateTime(2025, 5, 1), fixedToday, strings),
        equals('Thu, 1 May 2025'),
      );
    });

    test('buildTrendPointsForDetail handles weekly and yearly grouping', () {
      // Weekly: 1 point per series item
      final weeklyPoints = ReportDetailFormatters.buildTrendPointsForDetail(
        period: ReportPeriod.weekly,
        series: sampleSeries,
        today: fixedToday,
      );
      expect(weeklyPoints.length, equals(4));
      expect(weeklyPoints[1].isCurrentBucket, isTrue); // 2 May 2025 matches today

      // Yearly: always returns exactly 12 month buckets
      final yearlyPoints = ReportDetailFormatters.buildTrendPointsForDetail(
        period: ReportPeriod.yearly,
        series: sampleSeries,
        today: fixedToday,
        anchorYear: 2025,
      );
      expect(yearlyPoints.length, equals(12));
      // May is index 4 (month 5)
      expect(yearlyPoints[4].completed, equals(15));
      expect(yearlyPoints[4].total, equals(20));
      expect(yearlyPoints[4].percent, equals(75.0));
      expect(yearlyPoints[4].isCurrentBucket, isTrue);
      // Other months have 0
      expect(yearlyPoints[0].completed, equals(0));
      expect(yearlyPoints[0].isCurrentBucket, isFalse);
    });
  });
}
