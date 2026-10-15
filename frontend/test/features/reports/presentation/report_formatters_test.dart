import 'package:flutter_test/flutter_test.dart';

import 'package:amaal_tracker/app/localization/app_strings_localized.dart';
import 'package:amaal_tracker/constants/enums/app_language.dart';
import 'package:amaal_tracker/features/reports/domain/models/completion_trend_point.dart';
import 'package:amaal_tracker/features/reports/domain/models/ibadah_progress.dart';
import 'package:amaal_tracker/features/reports/domain/models/report_date_range.dart';
import 'package:amaal_tracker/features/reports/domain/models/report_period.dart';
import 'package:amaal_tracker/features/reports/presentation/utils/report_formatters.dart';

void main() {
  final strings = LocalizedStrings.of(AppLanguage.english);

  group('ReportFormatters - Date Range Labels', () {
    test('Daily format produces "day Month year"', () {
      final range = ReportDateRange(
        period: ReportPeriod.daily,
        start: DateTime(2025, 5, 2),
        end: DateTime(2025, 5, 2),
        anchor: DateTime(2025, 5, 2),
      );
      expect(ReportFormatters.formatDateRange(range), equals('2 May 2025'));
    });

    test('Weekly format in same month produces "X Mon to Y Mon Year"', () {
      final range = ReportDateRange(
        period: ReportPeriod.weekly,
        start: DateTime(2025, 5, 12),
        end: DateTime(2025, 5, 18),
        anchor: DateTime(2025, 5, 15),
      );
      expect(
        ReportFormatters.formatDateRange(range),
        equals('12 May to 18 May 2025'),
      );
    });

    test('Weekly format across month boundary produces "X Mon1 to Y Mon2 Year"', () {
      final range = ReportDateRange(
        period: ReportPeriod.weekly,
        start: DateTime(2025, 4, 28),
        end: DateTime(2025, 5, 4),
        anchor: DateTime(2025, 5, 2),
      );
      expect(
        ReportFormatters.formatDateRange(range),
        equals('28 Apr to 4 May 2025'),
      );
    });

    test('Weekly format across year boundary includes both years', () {
      final range = ReportDateRange(
        period: ReportPeriod.weekly,
        start: DateTime(2024, 12, 29),
        end: DateTime(2025, 1, 4),
        anchor: DateTime(2025, 1, 1),
      );
      expect(
        ReportFormatters.formatDateRange(range),
        equals('29 Dec 2024 to 4 Jan 2025'),
      );
    });

    test('Monthly format produces "FullMonth Year"', () {
      final range = ReportDateRange(
        period: ReportPeriod.monthly,
        start: DateTime(2025, 5, 1),
        end: DateTime(2025, 5, 31),
        anchor: DateTime(2025, 5, 10),
      );
      expect(ReportFormatters.formatDateRange(range), equals('May 2025'));
    });

    test('Yearly format produces "Year"', () {
      final range = ReportDateRange(
        period: ReportPeriod.yearly,
        start: DateTime(2025, 1, 1),
        end: DateTime(2025, 12, 31),
        anchor: DateTime(2025, 6, 15),
      );
      expect(ReportFormatters.formatDateRange(range), equals('2025'));
    });
  });

  group('ReportFormatters - Number and Percentage Formatting', () {
    test('formatPercent rounds and clamps standard percentages', () {
      expect(ReportFormatters.formatPercent(79.6), equals('80%'));
      expect(ReportFormatters.formatPercent(80.2), equals('80%'));
      expect(ReportFormatters.formatPercent(0.0), equals('0%'));
      expect(ReportFormatters.formatPercent(100.0), equals('100%'));
    });

    test('formatPercent handles NaN and out-of-range safely', () {
      expect(ReportFormatters.formatPercent(double.nan), equals('0%'));
      expect(ReportFormatters.formatPercent(double.infinity), equals('0%'));
      expect(ReportFormatters.formatPercent(-15.0), equals('0%'));
      expect(ReportFormatters.formatPercent(120.0), equals('100%'));
    });

    test('formatNumber groups digits with commas', () {
      expect(ReportFormatters.formatNumber(0), equals('0'));
      expect(ReportFormatters.formatNumber(4), equals('4'));
      expect(ReportFormatters.formatNumber(120), equals('120'));
      expect(ReportFormatters.formatNumber(1250), equals('1,250'));
      expect(ReportFormatters.formatNumber(1000000), equals('1,000,000'));
    });

    test('formatRatio formats ratio string with grouped digits', () {
      expect(ReportFormatters.formatRatio(4, 5), equals('4 / 5'));
      expect(ReportFormatters.formatRatio(1250, 2000), equals('1,250 / 2,000'));
    });
  });

  group('ReportFormatters - Trend and Progress Helpers', () {
    test('formatTrendBucketXLabel maps weekdays for daily and weekly', () {
      final mondayPoint = CompletionTrendPoint(
        periodStart: DateTime(2025, 5, 5), // Monday
        periodEnd: DateTime(2025, 5, 5),
        percent: 80,
        completed: 4,
        total: 5,
      );
      expect(
        ReportFormatters.formatTrendBucketXLabel(mondayPoint, ReportPeriod.daily),
        equals('Mon'),
      );
      expect(
        ReportFormatters.formatTrendBucketXLabel(mondayPoint, ReportPeriod.weekly),
        equals('Mon'),
      );
    });

    test('formatTrendBucketXLabel returns day of month for monthly', () {
      final point = CompletionTrendPoint(
        periodStart: DateTime(2025, 5, 17),
        periodEnd: DateTime(2025, 5, 17),
        percent: 60,
        completed: 3,
        total: 5,
      );
      expect(
        ReportFormatters.formatTrendBucketXLabel(point, ReportPeriod.monthly),
        equals('17'),
      );
    });

    test('formatTrendBucketXLabel returns month short name for yearly', () {
      final point = CompletionTrendPoint(
        periodStart: DateTime(2025, 8, 1),
        periodEnd: DateTime(2025, 8, 31),
        percent: 75,
        completed: 30,
        total: 40,
      );
      expect(
        ReportFormatters.formatTrendBucketXLabel(point, ReportPeriod.yearly),
        equals('Aug'),
      );
    });

    test('formatIbadahProgressValue shows ratio when target exists, noGoal when not', () {
      const withTarget = IbadahProgress(
        type: IbadahType.salah,
        completed: 4,
        target: 5,
        unit: IbadahUnit.prayers,
      );
      const withoutTarget = IbadahProgress(
        type: IbadahType.duas,
        completed: 0,
        target: 0,
        unit: IbadahUnit.duas,
      );

      expect(
        ReportFormatters.formatIbadahProgressValue(withTarget, strings),
        equals('4 / 5'),
      );
      expect(
        ReportFormatters.formatIbadahProgressValue(withoutTarget, strings),
        equals('No goal'),
      );
    });

    test('formatOverviewTitle adapts per ReportPeriod', () {
      expect(
        ReportFormatters.formatOverviewTitle(ReportPeriod.daily, strings),
        equals('Daily Overview'),
      );
      expect(
        ReportFormatters.formatOverviewTitle(ReportPeriod.weekly, strings),
        equals('Weekly Overview'),
      );
      expect(
        ReportFormatters.formatOverviewTitle(ReportPeriod.monthly, strings),
        equals('Monthly Overview'),
      );
      expect(
        ReportFormatters.formatOverviewTitle(ReportPeriod.yearly, strings),
        equals('Yearly Overview'),
      );
    });

    test('formatTrendTrailingLabel adapts per ReportPeriod', () {
      expect(
        ReportFormatters.formatTrendTrailingLabel(ReportPeriod.daily, strings),
        equals('Last 7 Days'),
      );
      expect(
        ReportFormatters.formatTrendTrailingLabel(ReportPeriod.weekly, strings),
        equals('This Week'),
      );
      expect(
        ReportFormatters.formatTrendTrailingLabel(ReportPeriod.monthly, strings),
        equals('This Month'),
      );
      expect(
        ReportFormatters.formatTrendTrailingLabel(ReportPeriod.yearly, strings),
        equals('This Year'),
      );
    });
  });
}
