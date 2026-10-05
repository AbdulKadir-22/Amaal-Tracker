import 'package:amaal_tracker/features/home/presentation/widgets/daily_progress_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pumpCard(WidgetTester tester, DailyProgressCard card) async {
  await tester.pumpWidget(
    MaterialApp(home: Scaffold(body: card)),
  );
}

void main() {
  group('DailyProgressCard', () {
    testWidgets('shows 80% and 4 / 5 when four of five prayers are done',
        (tester) async {
      await _pumpCard(
        tester,
        const DailyProgressCard(
          completedTasks: 4,
          totalTasks: 5,
          streakDays: 3,
        ),
      );

      expect(find.text('80%'), findsOneWidget);
      expect(find.text('4 / 5', findRichText: true), findsOneWidget);
    });

    testWidgets('shows 100% and 5 / 5 when all five prayers are done',
        (tester) async {
      await _pumpCard(
        tester,
        const DailyProgressCard(
          completedTasks: 5,
          totalTasks: 5,
          streakDays: 12,
        ),
      );

      expect(find.text('100%'), findsOneWidget);
      expect(find.text('5 / 5', findRichText: true), findsOneWidget);
    });

    testWidgets('renders the localized streak day unit', (tester) async {
      await _pumpCard(
        tester,
        const DailyProgressCard(
          completedTasks: 1,
          totalTasks: 5,
          streakDays: 7,
          daysLabel: 'أيام',
        ),
      );

      expect(find.text('7 أيام'), findsOneWidget);
    });

    testWidgets('shows an exempt count instead of 0 / 5 during a period',
        (tester) async {
      await _pumpCard(
        tester,
        const DailyProgressCard(
          completedTasks: 0,
          totalTasks: 5,
          streakDays: 4,
          isPeriodMode: true,
        ),
      );

      expect(find.text('—', findRichText: true), findsOneWidget);
      expect(find.text('0 / 5', findRichText: true), findsNothing);
      expect(find.text('0%'), findsNothing);
    });
  });
}
