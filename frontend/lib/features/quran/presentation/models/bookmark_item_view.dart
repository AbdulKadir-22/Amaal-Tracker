import '../../domain/entities/bookmark_entity.dart';

class BookmarkItemView {
  final BookmarkEntity bookmark;
  final String surahNameEnglish;
  final String surahNameArabic;
  final String surahNameTransliteration;
  final String arabicSnippet;
  final String translation;
  final int page;
  final int juz;
  final DateTime createdAt;

  const BookmarkItemView({
    required this.bookmark,
    required this.surahNameEnglish,
    required this.surahNameArabic,
    this.surahNameTransliteration = '',
    required this.arabicSnippet,
    required this.translation,
    required this.page,
    required this.juz,
    required this.createdAt,
  });

  String get id => bookmark.id;
  int get surahId => bookmark.surahId;
  int get ayahNumber => bookmark.ayahNumber;
  String? get note => bookmark.note;
}
