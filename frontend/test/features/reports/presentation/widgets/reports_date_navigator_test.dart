import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:amaal_tracker/features/reports/domain/models/report_date_range.dart';
import 'package:amaal_tracker/features/reports/domain/models/report_period.dart';
import 'package:amaal_tracker/features/reports/presentation/widgets/reports_date_navigator.dart';

void main() {
  group('ReportsDateNavigator Widget Tests', () {
    testWidgets('renders daily date label and triggers previous navigation', (tester) async {
      int prevCalls = 0;
      int nextCalls = 0;

      final range = ReportDateRange(
        period: ReportPeriod.daily,
        start: DateTime(2025, 5, 2),
        end: DateTime(2025, 5, 2),
        anchor: DateTime(2025, 5, 2),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ReportsDateNavigator(
              range: range,
              canGoPrevious: true,
              canGoNext: false,
              isCurrent: true,
              onPreviousTap: () => prevCalls++,
              onNextTap: () => nextCalls++,
            ),
          ),
        ),
      );

      expect(find.text('2 May 2025'), findsOneWidget);

      // Tap previous chevron
      await tester.tap(find.byTooltip('Previous period'));
      await tester.pump();
      expect(prevCalls, equals(1));

      // Tap next chevron (disabled)
      await tester.tap(find.byTooltip('Next period'));
      await tester.pump();
      expect(nextCalls, equals(0)); // Should not increment
    });

    testWidgets('next button calls onNextTap when canGoNext is true', (tester) async {
      int nextCalls = 0;

      final range = ReportDateRange(
        period: ReportPeriod.daily,
        start: DateTime(2025, 5, 1),
        end: DateTime(2025, 5, 1),
        anchor: DateTime(2025, 5, 1),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ReportsDateNavigator(
              range: range,
              canGoPrevious: true,
              canGoNext: true,
              isCurrent: false,
              onPreviousTap: () {},
              onNextTap: () => nextCalls++,
            ),
          ),
        ),
      );

      await tester.tap(find.byTooltip('Next period'));
      await tester.pump();
      expect(nextCalls, equals(1));
    });

    testWidgets('displays Today affordance when isCurrent is false and tapping triggers onTodayTap', (tester) async {
      int todayCalls = 0;

      final range = ReportDateRange(
        period: ReportPeriod.weekly,
        start: DateTime(2025, 4, 28),
        end: DateTime(2025, 5, 4),
        anchor: DateTime(2025, 5, 1),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ReportsDateNavigator(
              range: range,
              canGoPrevious: true,
              canGoNext: true,
              isCurrent: false,
              onPreviousTap: () {},
              onNextTap: () {},
              onTodayTap: () => todayCalls++,
            ),
          ),
        ),
      );

      expect(find.text('Today'), findsOneWidget);
      await tester.tap(find.text('Today'));
      await tester.pump();
      expect(todayCalls, equals(1));
    });
  });
}
