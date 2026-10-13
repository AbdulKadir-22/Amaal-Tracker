import '../entities/ayah_entity.dart';
import '../entities/bookmark_entity.dart';
import '../entities/juz_entity.dart';
import '../entities/reading_progress_entity.dart';
import '../entities/reading_session_entity.dart';
import '../entities/surah_entity.dart';

abstract class QuranRepository {
  // Quran data
  Future<List<SurahEntity>> getSurahs();
  Future<SurahEntity?> getSurahById(int id);
  Future<List<AyahEntity>> getAyahsBySurah(int surahId);
  Future<AyahEntity?> getAyah(int surahId, int ayahNumber);
  Future<AyahEntity?> getAyahById(int id);
  Future<List<AyahEntity>> getAyahsByPage(int page);
  Future<List<AyahEntity>> getAyahsByJuz(int juz);
  Future<List<JuzEntity>> getJuzList();
  Future<int?> getPageForAyah(int surahId, int ayahNumber);
  Future<List<SurahEntity>> searchSurahs(String query);

  // Bookmarks
  Future<List<BookmarkEntity>> getBookmarks();
  Future<void> addBookmark(BookmarkEntity bookmark);
  Future<void> removeBookmark(String id);
  Future<bool> isBookmarked(int surahId, int ayahNumber);

  // Reading progress
  Future<ReadingProgressEntity?> getReadingProgress();
  Future<void> saveReadingProgress(ReadingProgressEntity progress);

  // Reading sessions
  Future<void> addReadingSession(ReadingSessionEntity session);
  Future<List<ReadingSessionEntity>> getReadingSessions({
    DateTime? from,
    DateTime? to,
    int? limit,
  });
}
