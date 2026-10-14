import 'package:amaal_tracker/features/quran/domain/entities/ayah_entity.dart';
import 'package:amaal_tracker/features/quran/domain/entities/bookmark_entity.dart';
import 'package:amaal_tracker/features/quran/domain/entities/juz_entity.dart';
import 'package:amaal_tracker/features/quran/domain/entities/reading_progress_entity.dart';
import 'package:amaal_tracker/features/quran/domain/entities/reading_session_entity.dart';
import 'package:amaal_tracker/features/quran/domain/entities/surah_entity.dart';
import 'package:amaal_tracker/features/quran/domain/repositories/quran_repository.dart';

class SharedFakeQuranRepository implements QuranRepository {
  List<SurahEntity> surahs = [];
  List<AyahEntity> ayahs = [];
  List<JuzEntity> juzList = [];
  List<BookmarkEntity> bookmarks = [];
  ReadingProgressEntity? progress;
  List<ReadingSessionEntity> sessions = [];

  @override
  Future<List<SurahEntity>> getSurahs() async => surahs;

  @override
  Future<SurahEntity?> getSurahById(int id) async {
    return surahs.cast<SurahEntity?>().firstWhere(
          (s) => s?.id == id,
          orElse: () => null,
        );
  }

  @override
  Future<List<AyahEntity>> getAyahsBySurah(int surahId) async {
    return ayahs.where((a) => a.surahId == surahId).toList();
  }

  @override
  Future<AyahEntity?> getAyah(int surahId, int ayahNumber) async {
    return ayahs.cast<AyahEntity?>().firstWhere(
          (a) => a?.surahId == surahId && a?.ayahNumber == ayahNumber,
          orElse: () => null,
        );
  }

  @override
  Future<AyahEntity?> getAyahById(int id) async {
    return ayahs.cast<AyahEntity?>().firstWhere(
          (a) => a?.id == id,
          orElse: () => null,
        );
  }

  @override
  Future<List<AyahEntity>> getAyahsByPage(int page) async {
    return ayahs.where((a) => a.page == page).toList();
  }

  @override
  Future<List<AyahEntity>> getAyahsByJuz(int juz) async {
    return ayahs.where((a) => a.juz == juz).toList();
  }

  @override
  Future<List<JuzEntity>> getJuzList() async => juzList;

  @override
  Future<int?> getPageForAyah(int surahId, int ayahNumber) async {
    final ayah = await getAyah(surahId, ayahNumber);
    return ayah?.page;
  }

  @override
  Future<List<SurahEntity>> searchSurahs(String query) async => surahs;

  @override
  Future<List<BookmarkEntity>> getBookmarks() async => List.unmodifiable(bookmarks);

  @override
  Future<void> addBookmark(BookmarkEntity bookmark) async {
    bookmarks.add(bookmark);
  }

  @override
  Future<void> removeBookmark(String id) async {
    bookmarks.removeWhere((b) => b.id == id);
  }

  @override
  Future<bool> isBookmarked(int surahId, int ayahNumber) async {
    return bookmarks.any((b) => b.surahId == surahId && b.ayahNumber == ayahNumber);
  }

  @override
  Future<ReadingProgressEntity?> getReadingProgress() async => progress;

  @override
  Future<void> saveReadingProgress(ReadingProgressEntity p) async {
    progress = p;
  }

  @override
  Future<void> addReadingSession(ReadingSessionEntity session) async {
    sessions.add(session);
  }

  @override
  Future<List<ReadingSessionEntity>> getReadingSessions({
    DateTime? from,
    DateTime? to,
    int? limit,
  }) async {
    return sessions;
  }
}
