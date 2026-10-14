import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:amaal_tracker/app/di/providers.dart';
import 'package:amaal_tracker/constants/enums/app_language.dart';
import 'package:amaal_tracker/features/home/presentation/providers/home_state_provider.dart';
import 'package:amaal_tracker/features/quran/domain/entities/bookmark_entity.dart';
import 'package:amaal_tracker/features/quran/presentation/models/bookmark_item_view.dart';
import 'package:amaal_tracker/features/quran/presentation/providers/bookmark_provider.dart';
import 'package:amaal_tracker/features/quran/presentation/screens/bookmarks_screen.dart';
import 'package:amaal_tracker/features/quran/presentation/widgets/bookmark_list_item.dart';

class FakeBookmarkNotifier extends StateNotifier<BookmarkState>
    implements BookmarkNotifier {
  bool loadCalled = false;
  bool refreshCalled = false;
  String? removedId;

  FakeBookmarkNotifier(super.initial);

  @override
  Future<void> load() async {
    loadCalled = true;
  }

  @override
  Future<void> refresh() async {
    refreshCalled = true;
  }

  @override
  Future<void> removeBookmark(String bookmarkId) async {
    removedId = bookmarkId;
    state = state.copyWith(
      bookmarks: state.bookmarks.where((b) => b.id != bookmarkId).toList(),
      items: state.items.where((i) => i.id != bookmarkId).toList(),
    );
  }

  @override
  Future<void> addBookmark(BookmarkEntity bookmark) async {}

  @override
  void setTab(BookmarkTab tab) {
    state = state.copyWith(selectedTab: tab);
  }
}

class FakeHomeStateNotifier extends StateNotifier<HomeState>
    implements HomeNotifier {
  FakeHomeStateNotifier()
      : super(const HomeState(hijriDate: '', gregorianDate: ''));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  Widget buildTestableWidget({
    required BookmarkState bookmarkState,
    FakeBookmarkNotifier? notifier,
  }) {
    final fakeNotifier = notifier ?? FakeBookmarkNotifier(bookmarkState);

    return ProviderScope(
      overrides: [
        bookmarkNotifierProvider.overrideWith((ref) => fakeNotifier),
        homeStateProvider.overrideWith((ref) => FakeHomeStateNotifier()),
        languageProvider.overrideWith((ref) => AppLanguage.english),
      ],
      child: const MaterialApp(
        home: BookmarksScreen(),
      ),
    );
  }

  group('BookmarksScreen Widget Tests', () {
    testWidgets('renders empty state when bookmarks list is empty', (tester) async {
      await tester.pumpWidget(
        buildTestableWidget(
          bookmarkState: const BookmarkState(
            bookmarks: [],
            items: [],
            isLoading: false,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('No bookmarks yet'), findsOneWidget);
      expect(find.text('Browse Surahs'), findsOneWidget);
    });

    testWidgets('renders loaded bookmarks with BookmarkListItem', (tester) async {
      final sampleEntity = BookmarkEntity(
        id: 'b1',
        surahId: 2,
        ayahNumber: 255,
        page: 42,
        note: 'Ayat al-Kursi',
        createdAt: DateTime(2025, 1, 1),
      );

      final sampleItem = BookmarkItemView(
        bookmark: sampleEntity,
        surahNameTransliteration: 'Al-Baqarah',
        surahNameEnglish: 'The Cow',
        surahNameArabic: 'البقرة',
        arabicSnippet: 'اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ',
        translation: 'Allah - there is no deity except Him...',
        page: 42,
        juz: 3,
        createdAt: DateTime(2025, 1, 1),
      );

      await tester.pumpWidget(
        buildTestableWidget(
          bookmarkState: BookmarkState(
            bookmarks: [sampleEntity],
            items: [sampleItem],
            isLoading: false,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(BookmarkListItem), findsOneWidget);
      expect(find.text('Al-Baqarah (2:255)'), findsOneWidget);
      expect(find.text('Ayat al-Kursi'), findsOneWidget);
    });

    testWidgets('swipe dismisses bookmark and shows Undo snackbar', (tester) async {
      final sampleEntity = BookmarkEntity(
        id: 'b1',
        surahId: 2,
        ayahNumber: 255,
        page: 42,
        createdAt: DateTime(2025, 1, 1),
      );

      final sampleItem = BookmarkItemView(
        bookmark: sampleEntity,
        surahNameTransliteration: 'Al-Baqarah',
        surahNameEnglish: 'The Cow',
        surahNameArabic: 'البقرة',
        arabicSnippet: 'اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ',
        translation: 'Allah - there is no deity except Him...',
        page: 42,
        juz: 3,
        createdAt: DateTime(2025, 1, 1),
      );

      final notifier = FakeBookmarkNotifier(
        BookmarkState(
          bookmarks: [sampleEntity],
          items: [sampleItem],
          isLoading: false,
        ),
      );

      await tester.pumpWidget(
        buildTestableWidget(
          bookmarkState: notifier.state,
          notifier: notifier,
        ),
      );
      await tester.pumpAndSettle();

      // Swipe from right to left to dismiss
      await tester.drag(find.byType(Dismissible), const Offset(-500, 0));
      await tester.pumpAndSettle();

      expect(notifier.removedId, 'b1');
      expect(find.text('Undo'), findsOneWidget);
    });
  });
}
