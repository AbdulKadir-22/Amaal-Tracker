import '../entities/bookmark_entity.dart';
import '../repositories/quran_repository.dart';

class GetBookmarksUsecase {
  final QuranRepository repository;

  const GetBookmarksUsecase(this.repository);

  Future<List<BookmarkEntity>> call() async {
    final bookmarks = await repository.getBookmarks();
    final sorted = List<BookmarkEntity>.from(bookmarks);
    sorted.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return sorted;
  }
}
