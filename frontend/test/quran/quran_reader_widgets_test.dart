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
    testWidgets('does not render three dots menu button in ayah card', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AyahCard(
              ayah: testAyah,
              surah: testSurah,
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.more_vert_rounded), findsNothing);
    });

    testWidgets('strips Bismillah from Ayah 1 when surahId is not 1 or 9', (tester) async {
      const ayahBaqarah = AyahEntity(
        id: 8,
        surahId: 2,
        ayahNumber: 1,
        textArabic: 'بِسْمِ اللَّهِ الرَّحْمَـٰنِ الرَّحِيمِ الم',
        textClean: 'بسم الله الرحمن الرحيم الم',
        translation: 'Alif, Lam, Meem.',
        juz: 1,
        hizb: 1,
        page: 2,
        sajdah: false,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AyahCard(
              ayah: ayahBaqarah,
            ),
          ),
        ),
      );

      expect(find.text('الم'), findsOneWidget);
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
              onSettings: () {},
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

    testWidgets('Settings, Previous, and Next buttons trigger callbacks when enabled', (tester) async {
      bool previousTapped = false;
      bool nextTapped = false;
      bool settingsTapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: QuranReaderControls(
              isPreviousEnabled: true,
              isNextEnabled: true,
              onPrevious: () => previousTapped = true,
              onNext: () => nextTapped = true,
              onSettings: () => settingsTapped = true,
            ),
          ),
        ),
      );

      await tester.tap(find.text('Previous'));
      await tester.pump();
      expect(previousTapped, true);

      await tester.tap(find.text('Settings'));
      await tester.pump();
      expect(settingsTapped, true);

      await tester.tap(find.text('Next'));
      await tester.pump();
      expect(nextTapped, true);

      // Verify Go to and Play are not present
      expect(find.text('Go to'), findsNothing);
      expect(find.byIcon(Icons.play_arrow_rounded), findsNothing);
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
