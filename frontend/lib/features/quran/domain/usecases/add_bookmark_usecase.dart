import '../entities/bookmark_entity.dart';
import '../repositories/quran_repository.dart';

class AddBookmarkUsecase {
  final QuranRepository repository;

  const AddBookmarkUsecase(this.repository);

  Future<BookmarkEntity> call(BookmarkEntity bookmark) async {
    final existingBookmarks = await repository.getBookmarks();
    final duplicate = existingBookmarks.cast<BookmarkEntity?>().firstWhere(
          (b) => b?.surahId == bookmark.surahId && b?.ayahNumber == bookmark.ayahNumber,
          orElse: () => null,
        );

    if (duplicate != null) {
      return duplicate;
    }

    await repository.addBookmark(bookmark);
    return bookmark;
  }
}
