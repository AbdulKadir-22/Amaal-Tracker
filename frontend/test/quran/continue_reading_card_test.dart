import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:amaal_tracker/features/quran/presentation/widgets/continue_reading_card.dart';

void main() {
  group('ContinueReadingCard Widget Tests', () {
    testWidgets('renders populated state with Surah name and Continue button', (
      tester,
    ) async {
      bool continueTapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ContinueReadingCard(
              title: 'Continue Reading',
              surahName: 'Surah Al-Baqarah',
              ayahNumber: 255,
              page: 42,
              juz: 3,
              lastReadTime: 'Today, 08:15 PM',
              progressFraction: 0.5,
              isEmptyState: false,
              buttonLabel: 'Continue',
              pageLabel: 'Page',
              juzLabel: 'Juz',
              lastReadPrefix: 'Last read:',
              onContinue: () {
                continueTapped = true;
              },
            ),
          ),
        ),
      );

      expect(find.text('Continue Reading'), findsOneWidget);
      expect(find.text('Surah Al-Baqarah'), findsOneWidget);
      expect(find.text('Page 42 • Juz 3'), findsOneWidget);
      expect(find.text('Last read: Today, 08:15 PM'), findsOneWidget);
      expect(find.text('Continue'), findsOneWidget);

      await tester.tap(find.text('Continue'));
      expect(continueTapped, isTrue);
    });

    testWidgets('renders empty state with Start Reading variant', (
      tester,
    ) async {
      bool startTapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ContinueReadingCard(
              title: 'Start Reading',
              surahName: 'Surah Al-Fatihah',
              page: 1,
              juz: 1,
              isEmptyState: true,
              buttonLabel: 'Start',
              pageLabel: 'Page',
              juzLabel: 'Juz',
              lastReadPrefix: 'Last read:',
              onContinue: () {
                startTapped = true;
              },
            ),
          ),
        ),
      );

      expect(find.text('Start Reading'), findsOneWidget);
      expect(find.text('Surah Al-Fatihah'), findsOneWidget);
      expect(find.text('Page 1 • Juz 1'), findsOneWidget);
      expect(find.text('Start'), findsOneWidget);
      expect(find.textContaining('Last read:'), findsNothing);

      await tester.tap(find.text('Start'));
      expect(startTapped, isTrue);
    });
  });
}
