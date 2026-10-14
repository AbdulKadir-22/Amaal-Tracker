import '../entities/bookmark_entity.dart';
import '../repositories/quran_repository.dart';

class RemoveBookmarkUsecase {
  final QuranRepository repository;

  const RemoveBookmarkUsecase(this.repository);

  Future<void> byId(String id) async {
    await repository.removeBookmark(id);
  }

  Future<void> byAyah(int surahId, int ayahNumber) async {
    final bookmarks = await repository.getBookmarks();
    final target = bookmarks.cast<BookmarkEntity?>().firstWhere(
          (b) => b?.surahId == surahId && b?.ayahNumber == ayahNumber,
          orElse: () => null,
        );
    if (target != null) {
      await repository.removeBookmark(target.id);
    }
  }

  Future<void> call(String id) async {
    await byId(id);
  }
}
