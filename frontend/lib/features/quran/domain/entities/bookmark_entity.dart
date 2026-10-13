class BookmarkEntity {
  final String id;
  final int surahId;
  final int ayahNumber;
  final int page;
  final String? note;
  final DateTime createdAt;

  const BookmarkEntity({
    required this.id,
    required this.surahId,
    required this.ayahNumber,
    required this.page,
    this.note,
    required this.createdAt,
  });
}
