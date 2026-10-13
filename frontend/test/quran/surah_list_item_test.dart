import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:amaal_tracker/features/quran/domain/entities/surah_entity.dart';
import 'package:amaal_tracker/features/quran/presentation/widgets/surah_list_item.dart';

void main() {
  const dummySurah = SurahEntity(
    id: 1,
    nameArabic: 'الفاتحة',
    nameEnglish: 'The Opening',
    nameTransliteration: 'Al-Fatihah',
    revelationType: 'Meccan',
    ayahCount: 7,
    startPage: 1,
  );

  group('SurahListItem Widget Tests', () {
    testWidgets('renders number, Arabic name, transliteration, count and type', (
      tester,
    ) async {
      bool itemTapped = false;
      bool bookmarkTapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SurahListItem(
              surah: dummySurah,
              onTap: () => itemTapped = true,
              onBookmarkTap: () => bookmarkTapped = true,
              ayahCountLabel: 'Ayahs',
              revelationTypeLabel: 'Meccan',
            ),
          ),
        ),
      );

      // Verify Surah ID badge
      expect(find.text('1'), findsOneWidget);

      // Verify Arabic name
      expect(find.text('الفاتحة'), findsOneWidget);

      // Verify Transliteration
      expect(find.text('Al-Fatihah'), findsOneWidget);

      // Verify Ayah count and revelation type
      expect(find.text('7 Ayahs • Meccan'), findsOneWidget);

      // Verify Tap callback
      await tester.tap(find.text('Al-Fatihah'));
      expect(itemTapped, isTrue);

      // Verify Bookmark callback
      await tester.tap(find.byIcon(Icons.bookmark_outline_rounded));
      expect(bookmarkTapped, isTrue);
    });
  });
}
