import 'package:flutter_test/flutter_test.dart';
import 'package:amaal_tracker/features/reports/domain/models/report_date_range.dart';
import 'package:amaal_tracker/features/reports/domain/models/report_period.dart';
import 'package:amaal_tracker/features/reports/domain/models/report_summary.dart';

void main() {
  group('ReportSummary', () {
    final testRange = ReportDateRange.forPeriod(
      ReportPeriod.daily,
      DateTime(2026, 10, 15),
    );

    test('exact design rule: 4 completed, 1 missed, 1 skipped = 80%', () {
      final summary = ReportSummary(
        range: testRange,
        completed: 4,
        missed: 1,
        skipped: 1,
        pending: 0,
      );

      expect(summary.total, equals(6));
      expect(summary.countedTotal, equals(5)); // 6 - 1 skipped = 5
      expect(summary.completionRatio, closeTo(0.8, 0.0001));
      expect(summary.completionPercent, closeTo(80.0, 0.0001));
      expect(summary.hasData, isTrue);
    });

    test('all skipped yields 0% completion but hasData is true', () {
      final summary = ReportSummary(
        range: testRange,
        completed: 0,
        missed: 0,
        skipped: 5,
        pending: 0,
      );

      expect(summary.total, equals(5));
      expect(summary.countedTotal, equals(0));
      expect(summary.completionPercent, equals(0.0));
      expect(summary.completionRatio, equals(0.0));
      expect(summary.hasData, isTrue);
    });

    test('only pending yields 0% completion and hasData is true', () {
      final summary = ReportSummary(
        range: testRange,
        completed: 0,
        missed: 0,
        skipped: 0,
        pending: 5,
      );

      expect(summary.total, equals(5));
      expect(summary.countedTotal, equals(5));
      expect(summary.completionPercent, equals(0.0));
      expect(summary.hasData, isTrue);
    });

    test('zero total yields 0% completion and hasData is false', () {
      final summary = ReportSummary(
        range: testRange,
        completed: 0,
        missed: 0,
        skipped: 0,
        pending: 0,
      );

      expect(summary.total, equals(0));
      expect(summary.countedTotal, equals(0));
      expect(summary.completionPercent, equals(0.0));
      expect(summary.completionRatio, equals(0.0));
      expect(summary.hasData, isFalse);
    });

    test('value equality and copyWith', () {
      final s1 = ReportSummary(range: testRange, completed: 3);
      final s2 = ReportSummary(range: testRange, completed: 3);
      final s3 = s1.copyWith(completed: 4);

      expect(s1, equals(s2));
      expect(s1.hashCode, equals(s2.hashCode));
      expect(s3.completed, equals(4));
    });
  });
}
