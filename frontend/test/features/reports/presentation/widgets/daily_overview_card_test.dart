import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:amaal_tracker/features/reports/domain/models/report_date_range.dart';
import 'package:amaal_tracker/features/reports/domain/models/report_period.dart';
import 'package:amaal_tracker/features/reports/domain/models/report_summary.dart';
import 'package:amaal_tracker/features/reports/presentation/widgets/daily_overview_card.dart';

void main() {
  final range = ReportDateRange(
    period: ReportPeriod.daily,
    start: DateTime(2025, 5, 2),
    end: DateTime(2025, 5, 2),
    anchor: DateTime(2025, 5, 2),
  );

  group('DailyOverviewCard Widget Tests', () {
    testWidgets('renders completion percent and the three status counts correctly', (tester) async {
      final summary = ReportSummary(
        range: range,
        completed: 4,
        missed: 1,
        skipped: 1,
        pending: 0,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DailyOverviewCard(
              period: ReportPeriod.daily,
              summary: summary,
            ),
          ),
        ),
      );

      // Title
      expect(find.text('Daily Overview'), findsOneWidget);

      // 4 completed out of (4 + 1) = 80% (skipped is excluded from denominator)
      expect(find.text('80%'), findsOneWidget);

      // Status tile numbers
      expect(find.text('4'), findsOneWidget); // Completed
      expect(find.text('1'), findsNWidgets(2)); // Missed and Skipped
      expect(find.text('Completed'), findsNWidgets(2)); // Ring subtitle and tile caption
      expect(find.text('Missed'), findsOneWidget);
      expect(find.text('Skipped'), findsOneWidget);
    });

    testWidgets('renders pending caption when pending > 0', (tester) async {
      final summary = ReportSummary(
        range: range,
        completed: 4,
        missed: 1,
        skipped: 1,
        pending: 2,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DailyOverviewCard(
              period: ReportPeriod.daily,
              summary: summary,
            ),
          ),
        ),
      );

      // Pending caption
      expect(find.text('2 pending today'), findsOneWidget);
    });

    testWidgets('renders 0% safely when no items are countable', (tester) async {
      final summary = ReportSummary(
        range: range,
        completed: 0,
        missed: 0,
        skipped: 3, // only skipped items, countedTotal is 0
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DailyOverviewCard(
              period: ReportPeriod.daily,
              summary: summary,
            ),
          ),
        ),
      );

      expect(find.text('0%'), findsOneWidget);
      expect(find.text('3'), findsOneWidget); // Skipped count
    });

    testWidgets('adapts title for weekly, monthly, and yearly periods', (tester) async {
      final summary = ReportSummary(range: range, completed: 5, missed: 2);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DailyOverviewCard(
              period: ReportPeriod.weekly,
              summary: summary,
            ),
          ),
        ),
      );
      expect(find.text('Weekly Overview'), findsOneWidget);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DailyOverviewCard(
              period: ReportPeriod.monthly,
              summary: summary,
            ),
          ),
        ),
      );
      expect(find.text('Monthly Overview'), findsOneWidget);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DailyOverviewCard(
              period: ReportPeriod.yearly,
              summary: summary,
            ),
          ),
        ),
      );
      expect(find.text('Yearly Overview'), findsOneWidget);
    });

    testWidgets('renders without overflow on narrow width (320px) and large text scale (1.3x)', (tester) async {
      tester.view.physicalSize = const Size(320 * 3, 600 * 3);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(() => tester.view.reset());

      final summary = ReportSummary(
        range: range,
        completed: 1250,
        missed: 45,
        skipped: 12,
        pending: 3,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(
              textScaler: TextScaler.linear(1.3),
              size: Size(320, 600),
            ),
            child: Scaffold(
              body: DailyOverviewCard(
                period: ReportPeriod.daily,
                summary: summary,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('1,250'), findsOneWidget);
    });
  });
}
