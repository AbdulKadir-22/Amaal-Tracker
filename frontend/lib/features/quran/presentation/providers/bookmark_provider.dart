import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/bookmark_entity.dart';
import '../../domain/usecases/add_bookmark_usecase.dart';
import '../../domain/usecases/get_ayah_usecase.dart';
import '../../domain/usecases/get_bookmarks_usecase.dart';
import '../../domain/usecases/get_surahs_usecase.dart';
import '../../domain/usecases/remove_bookmark_usecase.dart';
import '../models/bookmark_item_view.dart';

enum BookmarkTab {
  bookmarks,
  recent,
}

class BookmarkState {
  final List<BookmarkEntity> bookmarks;
  final List<BookmarkItemView> items;
  final BookmarkTab selectedTab;
  final bool isLoading;
  final String? errorMessage;

  const BookmarkState({
    this.bookmarks = const [],
    this.items = const [],
    this.selectedTab = BookmarkTab.bookmarks,
    this.isLoading = false,
    this.errorMessage,
  });

  int get count => bookmarks.length;

  List<BookmarkItemView> get displayedItems {
    if (selectedTab == BookmarkTab.recent) {
      // Sort newest first and take 10
      final sorted = List<BookmarkItemView>.from(items)
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return sorted.take(10).toList();
    }
    return items;
  }

  BookmarkState copyWith({
    List<BookmarkEntity>? bookmarks,
    List<BookmarkItemView>? items,
    BookmarkTab? selectedTab,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return BookmarkState(
      bookmarks: bookmarks ?? this.bookmarks,
      items: items ?? this.items,
      selectedTab: selectedTab ?? this.selectedTab,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class BookmarkNotifier extends StateNotifier<BookmarkState> {
  final GetBookmarksUsecase _getBookmarksUsecase;
  final AddBookmarkUsecase _addBookmarkUsecase;
  final RemoveBookmarkUsecase _removeBookmarkUsecase;
  final GetSurahsUsecase? _getSurahsUsecase;
  final GetAyahUsecase? _getAyahUsecase;

  BookmarkNotifier({
    required GetBookmarksUsecase getBookmarksUsecase,
    required AddBookmarkUsecase addBookmarkUsecase,
    required RemoveBookmarkUsecase removeBookmarkUsecase,
    GetSurahsUsecase? getSurahsUsecase,
    GetAyahUsecase? getAyahUsecase,
  })  : _getBookmarksUsecase = getBookmarksUsecase,
        _addBookmarkUsecase = addBookmarkUsecase,
        _removeBookmarkUsecase = removeBookmarkUsecase,
        _getSurahsUsecase = getSurahsUsecase,
        _getAyahUsecase = getAyahUsecase,
        super(const BookmarkState()) {
    load();
  }

  Future<void> load() async {
    state = state.copyWith(isLoading: true, clearError: true);
    await _fetchBookmarks();
  }

  Future<void> refresh() async {
    if (state.isLoading) return;
    await _fetchBookmarks();
  }

  void setTab(BookmarkTab tab) {
    state = state.copyWith(selectedTab: tab);
  }

  Future<void> _fetchBookmarks() async {
    try {
      final bookmarks = await _getBookmarksUsecase();
      final items = await _enrichBookmarks(bookmarks);
      if (!mounted) return;
      state = state.copyWith(
        bookmarks: bookmarks,
        items: items,
        isLoading: false,
        clearError: true,
      );
    } catch (e) {
      if (!mounted) return;
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to load bookmarks: $e',
      );
    }
  }

  Future<List<BookmarkItemView>> _enrichBookmarks(List<BookmarkEntity> bookmarks) async {
    if (bookmarks.isEmpty) return const [];

    final surahs = await _getSurahsUsecase?.call() ?? const [];
    final surahMap = {for (final s in surahs) s.id: s};

    final items = <BookmarkItemView>[];
    for (final b in bookmarks) {
      final surah = surahMap[b.surahId];
      final ayah = await _getAyahUsecase?.call(b.surahId, b.ayahNumber);

      final surahNameEng = surah?.nameTransliteration.isNotEmpty == true
          ? surah!.nameTransliteration
          : (surah?.nameEnglish ?? 'Surah ${b.surahId}');
      final surahNameAr = surah?.nameArabic ?? '';

      items.add(
        BookmarkItemView(
          bookmark: b,
          surahNameEnglish: surah?.nameEnglish ?? 'Surah ${b.surahId}',
          surahNameArabic: surahNameAr,
          surahNameTransliteration: surahNameEng,
          arabicSnippet: ayah?.textArabic ?? '',
          translation: ayah?.translation ?? '',
          page: ayah?.page ?? b.page,
          juz: ayah?.juz ?? 1,
          createdAt: b.createdAt,
        ),
      );
    }
    return items;
  }

  Future<void> addBookmark(BookmarkEntity bookmark) async {
    final previousBookmarks = state.bookmarks;
    final previousItems = state.items;

    // Optimistically add
    state = state.copyWith(
      bookmarks: [bookmark, ...previousBookmarks],
      clearError: true,
    );

    try {
      final result = await _addBookmarkUsecase(bookmark);
      final enriched = await _enrichBookmarks([result]);
      final newItems = [if (enriched.isNotEmpty) enriched.first, ...previousItems.where((i) => i.id != result.id)];
      final updated = state.bookmarks.map((b) => b.id == bookmark.id ? result : b).toList();

      state = state.copyWith(bookmarks: updated, items: newItems);
    } catch (e) {
      // Rollback
      state = state.copyWith(
        bookmarks: previousBookmarks,
        items: previousItems,
        errorMessage: 'Failed to add bookmark: $e',
      );
    }
  }

  Future<void> removeBookmark(String id) async {
    final previousBookmarks = state.bookmarks;
    final previousItems = state.items;

    final updatedBookmarks = previousBookmarks.where((b) => b.id != id).toList();
    final updatedItems = previousItems.where((i) => i.id != id).toList();

    // Optimistic update
    state = state.copyWith(
      bookmarks: updatedBookmarks,
      items: updatedItems,
      clearError: true,
    );

    try {
      await _removeBookmarkUsecase.byId(id);
    } catch (e) {
      // Rollback on failure
      state = state.copyWith(
        bookmarks: previousBookmarks,
        items: previousItems,
        errorMessage: 'Failed to remove bookmark: $e',
      );
    }
  }
}
