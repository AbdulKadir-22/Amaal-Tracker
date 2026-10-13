import 'package:hive/hive.dart';
import '../../../../constants/storage/storage_keys.dart';
import '../models/ayah_model.dart';
import '../models/bookmark_model.dart';
import '../models/juz_model.dart';
import '../models/reading_progress_model.dart';
import '../models/reading_session_model.dart';
import '../models/surah_model.dart';
import 'quran_database.dart';

abstract class QuranLocalDatasource {
  // SQLite reads
  Future<List<SurahModel>> getSurahs();
  Future<SurahModel?> getSurahById(int id);
  Future<List<AyahModel>> getAyahsBySurah(int surahId);
  Future<AyahModel?> getAyah(int surahId, int ayahNumber);
  Future<AyahModel?> getAyahById(int id);
  Future<List<AyahModel>> getAyahsByPage(int page);
  Future<List<AyahModel>> getAyahsByJuz(int juz);
  Future<List<JuzModel>> getJuzList();
  Future<int?> getPageForAyah(int surahId, int ayahNumber);
  Future<List<SurahModel>> searchSurahs(String query);

  // Hive bookmarks
  Future<List<BookmarkModel>> getBookmarks();
  Future<void> addBookmark(BookmarkModel bookmark);
  Future<void> removeBookmark(String id);
  Future<bool> isBookmarked(int surahId, int ayahNumber);

  // Hive reading progress
  Future<ReadingProgressModel?> getReadingProgress();
  Future<void> saveReadingProgress(ReadingProgressModel progress);

  // Hive reading sessions
  Future<void> addReadingSession(ReadingSessionModel session);
  Future<List<ReadingSessionModel>> getReadingSessions({
    DateTime? from,
    DateTime? to,
    int? limit,
  });
}

class QuranLocalDatasourceImpl implements QuranLocalDatasource {
  final QuranDatabase _database;

  QuranLocalDatasourceImpl({QuranDatabase? database})
      : _database = database ?? QuranDatabase.instance;

  Box<BookmarkModel> get _bookmarksBox =>
      Hive.box<BookmarkModel>(StorageKeys.quranBookmarksBox);

  Box<ReadingProgressModel> get _progressBox =>
      Hive.box<ReadingProgressModel>(StorageKeys.quranProgressBox);

  Box<ReadingSessionModel> get _sessionsBox =>
      Hive.box<ReadingSessionModel>(StorageKeys.quranSessionsBox);

  static const String _progressKey = 'current_progress';

  // SQLite reads
  @override
  Future<List<SurahModel>> getSurahs() async {
    final db = await _database.database;
    final maps = await db.query('surahs', orderBy: 'id ASC');
    return maps.map((m) => SurahModel.fromMap(m)).toList();
  }

  @override
  Future<SurahModel?> getSurahById(int id) async {
    final db = await _database.database;
    final maps = await db.query(
      'surahs',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return SurahModel.fromMap(maps.first);
  }

  @override
  Future<List<AyahModel>> getAyahsBySurah(int surahId) async {
    final db = await _database.database;
    final maps = await db.query(
      'ayahs',
      where: 'surah_id = ?',
      whereArgs: [surahId],
      orderBy: 'ayah_number ASC',
    );
    return maps.map((m) => AyahModel.fromMap(m)).toList();
  }

  @override
  Future<AyahModel?> getAyah(int surahId, int ayahNumber) async {
    final db = await _database.database;
    final maps = await db.query(
      'ayahs',
      where: 'surah_id = ? AND ayah_number = ?',
      whereArgs: [surahId, ayahNumber],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return AyahModel.fromMap(maps.first);
  }

  @override
  Future<AyahModel?> getAyahById(int id) async {
    final db = await _database.database;
    final maps = await db.query(
      'ayahs',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return AyahModel.fromMap(maps.first);
  }

  @override
  Future<List<AyahModel>> getAyahsByPage(int page) async {
    final db = await _database.database;
    final maps = await db.query(
      'ayahs',
      where: 'page = ?',
      whereArgs: [page],
      orderBy: 'id ASC',
    );
    return maps.map((m) => AyahModel.fromMap(m)).toList();
  }

  @override
  Future<List<AyahModel>> getAyahsByJuz(int juz) async {
    final db = await _database.database;
    final maps = await db.query(
      'ayahs',
      where: 'juz = ?',
      whereArgs: [juz],
      orderBy: 'id ASC',
    );
    return maps.map((m) => AyahModel.fromMap(m)).toList();
  }

  @override
  Future<List<JuzModel>> getJuzList() async {
    final db = await _database.database;
    final maps = await db.query('juz', orderBy: 'id ASC');
    return maps.map((m) => JuzModel.fromMap(m)).toList();
  }

  @override
  Future<int?> getPageForAyah(int surahId, int ayahNumber) async {
    final db = await _database.database;
    final maps = await db.query(
      'ayahs',
      columns: ['page'],
      where: 'surah_id = ? AND ayah_number = ?',
      whereArgs: [surahId, ayahNumber],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return maps.first['page'] as int?;
  }

  @override
  Future<List<SurahModel>> searchSurahs(String query) async {
    final db = await _database.database;
    final q = '%$query%';
    final maps = await db.query(
      'surahs',
      where: 'name_english LIKE ? OR name_transliteration LIKE ? OR name_arabic LIKE ?',
      whereArgs: [q, q, q],
      orderBy: 'id ASC',
    );
    return maps.map((m) => SurahModel.fromMap(m)).toList();
  }

  // Hive Bookmarks
  @override
  Future<List<BookmarkModel>> getBookmarks() async {
    return _bookmarksBox.values.toList();
  }

  @override
  Future<void> addBookmark(BookmarkModel bookmark) async {
    await _bookmarksBox.put(bookmark.id, bookmark);
  }

  @override
  Future<void> removeBookmark(String id) async {
    await _bookmarksBox.delete(id);
  }

  @override
  Future<bool> isBookmarked(int surahId, int ayahNumber) async {
    return _bookmarksBox.values.any(
      (b) => b.surahId == surahId && b.ayahNumber == ayahNumber,
    );
  }

  // Hive Reading Progress
  @override
  Future<ReadingProgressModel?> getReadingProgress() async {
    return _progressBox.get(_progressKey);
  }

  @override
  Future<void> saveReadingProgress(ReadingProgressModel progress) async {
    await _progressBox.put(_progressKey, progress);
  }

  // Hive Reading Sessions
  @override
  Future<void> addReadingSession(ReadingSessionModel session) async {
    await _sessionsBox.put(session.id, session);
  }

  @override
  Future<List<ReadingSessionModel>> getReadingSessions({
    DateTime? from,
    DateTime? to,
    int? limit,
  }) async {
    var sessions = _sessionsBox.values.toList();

    if (from != null) {
      sessions = sessions.where((s) {
        final date = DateTime.tryParse(s.startedAtIso);
        return date != null && (date.isAfter(from) || date.isAtSameMomentAs(from));
      }).toList();
    }

    if (to != null) {
      sessions = sessions.where((s) {
        final date = DateTime.tryParse(s.startedAtIso);
        return date != null && (date.isBefore(to) || date.isAtSameMomentAs(to));
      }).toList();
    }

    // Sort by startedAt descending (latest first)
    sessions.sort((a, b) => b.startedAtIso.compareTo(a.startedAtIso));

    if (limit != null && limit > 0 && sessions.length > limit) {
      sessions = sessions.sublist(0, limit);
    }

    return sessions;
  }
}
