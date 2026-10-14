import 'package:flutter_test/flutter_test.dart';
import 'package:amaal_tracker/features/quran/domain/entities/ayah_entity.dart';
import 'package:amaal_tracker/features/quran/domain/entities/bookmark_entity.dart';
import 'package:amaal_tracker/features/quran/domain/entities/surah_entity.dart';
import 'package:amaal_tracker/features/quran/domain/usecases/add_bookmark_usecase.dart';
import 'package:amaal_tracker/features/quran/domain/usecases/get_ayah_usecase.dart';
import 'package:amaal_tracker/features/quran/domain/usecases/get_bookmarks_usecase.dart';
import 'package:amaal_tracker/features/quran/domain/usecases/get_surahs_usecase.dart';
import 'package:amaal_tracker/features/quran/domain/usecases/remove_bookmark_usecase.dart';
import 'package:amaal_tracker/features/quran/presentation/providers/bookmark_provider.dart';

import 'fake_quran_repository.dart';

void main() {
  late SharedFakeQuranRepository repository;
  late BookmarkNotifier notifier;

  setUp(() async {
    repository = SharedFakeQuranRepository();

    repository.surahs = [
      const SurahEntity(
        id: 1,
        nameArabic: 'الفاتحة',
        nameEnglish: 'The Opening',
        nameTransliteration: 'Al-Fatihah',
        ayahCount: 7,
        revelationType: 'Meccan',
        startPage: 1,
      ),
    ];

    repository.ayahs = [
      const AyahEntity(
        id: 1,
        surahId: 1,
        ayahNumber: 1,
        page: 1,
        juz: 1,
        hizb: 1,
        sajdah: false,
        textArabic: 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
        textClean: 'بسم الله الرحمن الرحيم',
        translation: 'In the name of Allah, the Entirely Merciful, the Especially Merciful.',
      ),
    ];

    // Seed repository with a bookmark
    await repository.addBookmark(
      BookmarkEntity(
        id: 'bm1',
        surahId: 1,
        ayahNumber: 1,
        page: 1,
        createdAt: DateTime.now(),
      ),
    );

    notifier = BookmarkNotifier(
      getBookmarksUsecase: GetBookmarksUsecase(repository),
      addBookmarkUsecase: AddBookmarkUsecase(repository),
      removeBookmarkUsecase: RemoveBookmarkUsecase(repository),
      getSurahsUsecase: GetSurahsUsecase(repository),
      getAyahUsecase: GetAyahUsecase(repository),
    );
  });

  group('BookmarkNotifier - Phase 6 Enrichment and Operations', () {
    test('loads and enriches bookmarks with surah name and snippet', () async {
      await notifier.load();

      expect(notifier.state.items.length, 1);
      final item = notifier.state.items.first;
      expect(item.id, 'bm1');
      expect(item.surahId, 1);
      expect(item.ayahNumber, 1);
      expect(item.surahNameTransliteration, 'Al-Fatihah');
      expect(item.arabicSnippet, isNotEmpty);
    });

    test('removeBookmark removes optimistically and updates state', () async {
      await notifier.load();
      expect(notifier.state.bookmarks.length, 1);

      await notifier.removeBookmark('bm1');
      expect(notifier.state.bookmarks.isEmpty, isTrue);

      final stored = await repository.getBookmarks();
      expect(stored.isEmpty, isTrue);
    });

    test('addBookmark re-adds bookmark after undo', () async {
      await notifier.load();
      await notifier.removeBookmark('bm1');
      expect(notifier.state.bookmarks.isEmpty, isTrue);

      await notifier.addBookmark(
        BookmarkEntity(
          id: 'bm1',
          surahId: 1,
          ayahNumber: 1,
          page: 1,
          note: 'Restored note',
          createdAt: DateTime.now(),
        ),
      );
      expect(notifier.state.bookmarks.length, 1);
      expect(notifier.state.bookmarks.first.note, 'Restored note');
    });

    test('setTab switches tab correctly', () async {
      await notifier.load();
      expect(notifier.state.selectedTab, BookmarkTab.bookmarks);

      notifier.setTab(BookmarkTab.recent);
      expect(notifier.state.selectedTab, BookmarkTab.recent);
    });

    test('refresh ignores duplicate calls while loading', () async {
      await notifier.load();

      // Fire multiple refreshes concurrently
      final f1 = notifier.refresh();
      final f2 = notifier.refresh();

      await Future.wait([f1, f2]);
      expect(notifier.state.isLoading, isFalse);
    });
  });
}
