import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:amaal_tracker/features/quran/domain/entities/ayah_entity.dart';
import 'package:amaal_tracker/features/quran/domain/entities/surah_entity.dart';
import 'package:amaal_tracker/features/quran/presentation/widgets/ayah_card.dart';
import 'package:amaal_tracker/features/quran/presentation/widgets/quran_reader_controls.dart';
import 'package:amaal_tracker/features/quran/presentation/widgets/quran_reader_selector_bar.dart';

void main() {
  const testSurah = SurahEntity(
    id: 1,
    nameArabic: 'الفاتحة',
    nameEnglish: 'The Opening',
    nameTransliteration: 'Al-Fatiha',
    revelationType: 'Meccan',
    ayahCount: 7,
    startPage: 1,
  );

  const testAyah = AyahEntity(
    id: 1,
    surahId: 1,
    ayahNumber: 1,
    textArabic: 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
    textClean: 'بسم الله الرحمن الرحيم',
    translation: 'In the name of Allah, the Entirely Merciful, the Especially Merciful.',
    juz: 1,
    hizb: 1,
    page: 1,
    sajdah: false,
  );

  group('AyahCard Widget Tests', () {
    testWidgets('shows Arabic, translation, reference when showTranslation is true', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AyahCard(
              ayah: testAyah,
              surah: testSurah,
              showTranslation: true,
              onActionMenu: () {},
            ),
          ),
        ),
      );

      expect(find.text(testAyah.textArabic), findsOneWidget);
      expect(find.text(testAyah.translation!), findsOneWidget);
      expect(find.text('(Al-Fatiha: 1:1)'), findsOneWidget);
    });

    testWidgets('hides translation when showTranslation is false', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AyahCard(
              ayah: testAyah,
              surah: testSurah,
              showTranslation: false,
              onActionMenu: () {},
            ),
          ),
        ),
      );

      expect(find.text(testAyah.textArabic), findsOneWidget);
      expect(find.text(testAyah.translation!), findsNothing);
      expect(find.text('(Al-Fatiha: 1:1)'), findsOneWidget);
    });
  });

  group('QuranReaderControls Widget Tests', () {
    testWidgets('disables Previous at start and Next at end', (tester) async {
      bool previousTapped = false;
      bool nextTapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: QuranReaderControls(
              isPreviousEnabled: false,
              isNextEnabled: false,
              onPrevious: () => previousTapped = true,
              onNext: () => nextTapped = true,
              onGoTo: () {},
              onSettings: () {},
              onPlay: () {},
            ),
          ),
        ),
      );

      await tester.tap(find.text('Previous'));
      await tester.pump();
      expect(previousTapped, false);

      await tester.tap(find.text('Next'));
      await tester.pump();
      expect(nextTapped, false);
    });

    testWidgets('Play button triggers onPlay callback and shows snackbar', (tester) async {
      bool playTapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) {
                return QuranReaderControls(
                  isPreviousEnabled: true,
                  isNextEnabled: true,
                  onPrevious: () {},
                  onNext: () {},
                  onGoTo: () {},
                  onSettings: () {},
                  onPlay: () {
                    playTapped = true;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Audio playback coming soon')),
                    );
                  },
                );
              },
            ),
          ),
        ),
      );

      await tester.tap(find.byType(InkWell).at(2)); // Play button
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(playTapped, true);
      expect(find.text('Audio playback coming soon'), findsOneWidget);
    });
  });

  group('QuranReaderSelectorBar Widget Tests', () {
    testWidgets('shows the current Surah, Page, and Juz values', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: QuranReaderSelectorBar(
              surahName: 'Al-Baqarah',
              pageNumber: 12,
              juzNumber: 1,
              onTapSurah: () {},
              onTapPage: () {},
              onTapJuz: () {},
            ),
          ),
        ),
      );

      expect(find.text('Al-Baqarah'), findsOneWidget);
      expect(find.text('12'), findsOneWidget);
      expect(find.text('1'), findsOneWidget);
      expect(find.text('Surah'), findsOneWidget);
      expect(find.text('Page'), findsOneWidget);
      expect(find.text('Juz'), findsOneWidget);
    });
  });
}
