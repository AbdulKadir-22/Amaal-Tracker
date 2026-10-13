import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/bookmark_entity.dart';
import '../../domain/usecases/add_bookmark_usecase.dart';
import '../../domain/usecases/get_bookmarks_usecase.dart';
import '../../domain/usecases/remove_bookmark_usecase.dart';

class BookmarkState {
  final List<BookmarkEntity> bookmarks;
  final bool isLoading;
  final String? errorMessage;

  const BookmarkState({
    this.bookmarks = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  int get count => bookmarks.length;

  BookmarkState copyWith({
    List<BookmarkEntity>? bookmarks,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return BookmarkState(
      bookmarks: bookmarks ?? this.bookmarks,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class BookmarkNotifier extends StateNotifier<BookmarkState> {
  final GetBookmarksUsecase _getBookmarksUsecase;
  final AddBookmarkUsecase _addBookmarkUsecase;
  final RemoveBookmarkUsecase _removeBookmarkUsecase;

  BookmarkNotifier({
    required GetBookmarksUsecase getBookmarksUsecase,
    required AddBookmarkUsecase addBookmarkUsecase,
    required RemoveBookmarkUsecase removeBookmarkUsecase,
  })  : _getBookmarksUsecase = getBookmarksUsecase,
        _addBookmarkUsecase = addBookmarkUsecase,
        _removeBookmarkUsecase = removeBookmarkUsecase,
        super(const BookmarkState()) {
    load();
  }

  Future<void> load() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final bookmarks = await _getBookmarksUsecase();
      if (!mounted) return;
      state = state.copyWith(
        bookmarks: bookmarks,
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

  Future<void> addBookmark(BookmarkEntity bookmark) async {
    final previousBookmarks = state.bookmarks;
    // Optimistic addition
    state = state.copyWith(
      bookmarks: [bookmark, ...previousBookmarks],
      clearError: true,
    );

    try {
      final result = await _addBookmarkUsecase(bookmark);
      // Replace with result in case it was a duplicate
      final updated = state.bookmarks.map((b) => b.id == bookmark.id ? result : b).toList();
      state = state.copyWith(bookmarks: updated);
    } catch (e) {
      // Rollback
      state = state.copyWith(
        bookmarks: previousBookmarks,
        errorMessage: 'Failed to add bookmark: $e',
      );
    }
  }

  Future<void> removeBookmark(String id) async {
    final previousBookmarks = state.bookmarks;
    final updatedBookmarks = previousBookmarks.where((b) => b.id != id).toList();

    // Optimistic update
    state = state.copyWith(
      bookmarks: updatedBookmarks,
      clearError: true,
    );

    try {
      await _removeBookmarkUsecase.byId(id);
    } catch (e) {
      // Rollback on failure
      state = state.copyWith(
        bookmarks: previousBookmarks,
        errorMessage: 'Failed to remove bookmark: $e',
      );
    }
  }
}
