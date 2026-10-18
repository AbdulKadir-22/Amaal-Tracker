import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:amaal_tracker/features/reports/domain/models/completion_trend_point.dart';
import 'package:amaal_tracker/features/reports/domain/models/report_period.dart';
import 'package:amaal_tracker/features/reports/presentation/widgets/completion_trend_chart.dart';

void main() {
  group('CompletionTrendChart Widget Tests', () {
    testWidgets('renders daily 7-bar chart with percent labels and current bucket', (tester) async {
      final points = List.generate(7, (i) {
        final date = DateTime(2025, 5, 2 - 6 + i);
        final isCurrent = i == 6; // last point is current
        return CompletionTrendPoint(
          periodStart: date,
          periodEnd: date,
          percent: i == 2 ? 0.0 : (60.0 + i * 5),
          completed: i == 2 ? 0 : (3 + i % 2),
          total: i == 2 ? 0 : 5, // index 2 has total 0 (no data)
          isCurrentBucket: isCurrent,
        );
      });

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CompletionTrendChart(
              points: points,
              period: ReportPeriod.daily,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Completion Trend'), findsOneWidget);
      expect(find.text('Last 7 Days'), findsOneWidget);

      // Verify custom painter is present inside RepaintBoundary
      expect(find.byType(CustomPaint), findsWidgets);
      expect(find.byType(RepaintBoundary), findsWidgets);
    });

    testWidgets('renders monthly 31-bar chart and yearly 12-bar chart without crashing', (tester) async {
      // 31 monthly points
      final monthlyPoints = List.generate(31, (i) {
        final date = DateTime(2025, 5, i + 1);
        return CompletionTrendPoint(
          periodStart: date,
          periodEnd: date,
          percent: (i % 2 == 0) ? 80.0 : 40.0,
          completed: 4,
          total: 5,
        );
      });

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CompletionTrendChart(
              points: monthlyPoints,
              period: ReportPeriod.monthly,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('This Month'), findsOneWidget);

      // 12 yearly points
      final yearlyPoints = List.generate(12, (i) {
        return CompletionTrendPoint(
          periodStart: DateTime(2025, i + 1, 1),
          periodEnd: DateTime(2025, i + 1, 28),
          percent: 70.0 + i,
          completed: 70,
          total: 100,
        );
      });

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CompletionTrendChart(
              points: yearlyPoints,
              period: ReportPeriod.yearly,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('This Year'), findsOneWidget);
    });

    testWidgets('tapping chart triggers touch tooltip display', (tester) async {
      final points = List.generate(7, (i) {
        final date = DateTime(2025, 5, 2 - 6 + i);
        return CompletionTrendPoint(
          periodStart: date,
          periodEnd: date,
          percent: 80.0,
          completed: 4,
          total: 5,
        );
      });

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CompletionTrendChart(
              points: points,
              period: ReportPeriod.daily,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Tap on the chart area
      await tester.tapAt(const Offset(100, 100));
      await tester.pump();

      // Tooltip should be displayed
      expect(find.textContaining('80%'), findsWidgets);
    });
  });
}
