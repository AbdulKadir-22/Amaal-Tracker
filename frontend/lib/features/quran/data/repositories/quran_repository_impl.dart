import '../../domain/entities/ayah_entity.dart';
import '../../domain/entities/bookmark_entity.dart';
import '../../domain/entities/juz_entity.dart';
import '../../domain/entities/reading_progress_entity.dart';
import '../../domain/entities/reading_session_entity.dart';
import '../../domain/entities/surah_entity.dart';
import '../../domain/repositories/quran_repository.dart';
import '../datasources/quran_local_datasource.dart';
import '../models/bookmark_model.dart';
import '../models/reading_progress_model.dart';
import '../models/reading_session_model.dart';

class QuranRepositoryImpl implements QuranRepository {
  final QuranLocalDatasource localDatasource;

  QuranRepositoryImpl({required this.localDatasource});

  @override
  Future<List<SurahEntity>> getSurahs() async {
    final models = await localDatasource.getSurahs();
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<SurahEntity?> getSurahById(int id) async {
    final model = await localDatasource.getSurahById(id);
    return model?.toEntity();
  }

  @override
  Future<List<AyahEntity>> getAyahsBySurah(int surahId) async {
    final models = await localDatasource.getAyahsBySurah(surahId);
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<AyahEntity?> getAyah(int surahId, int ayahNumber) async {
    final model = await localDatasource.getAyah(surahId, ayahNumber);
    return model?.toEntity();
  }

  @override
  Future<AyahEntity?> getAyahById(int id) async {
    final model = await localDatasource.getAyahById(id);
    return model?.toEntity();
  }

  @override
  Future<List<AyahEntity>> getAyahsByPage(int page) async {
    final models = await localDatasource.getAyahsByPage(page);
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<List<AyahEntity>> getAyahsByJuz(int juz) async {
    final models = await localDatasource.getAyahsByJuz(juz);
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<List<JuzEntity>> getJuzList() async {
    final models = await localDatasource.getJuzList();
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<int?> getPageForAyah(int surahId, int ayahNumber) async {
    return await localDatasource.getPageForAyah(surahId, ayahNumber);
  }

  @override
  Future<List<SurahEntity>> searchSurahs(String query) async {
    final models = await localDatasource.searchSurahs(query);
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<List<BookmarkEntity>> getBookmarks() async {
    final models = await localDatasource.getBookmarks();
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<void> addBookmark(BookmarkEntity bookmark) async {
    await localDatasource.addBookmark(BookmarkModel.fromEntity(bookmark));
  }

  @override
  Future<void> removeBookmark(String id) async {
    await localDatasource.removeBookmark(id);
  }

  @override
  Future<bool> isBookmarked(int surahId, int ayahNumber) async {
    return await localDatasource.isBookmarked(surahId, ayahNumber);
  }

  @override
  Future<ReadingProgressEntity?> getReadingProgress() async {
    final model = await localDatasource.getReadingProgress();
    return model?.toEntity();
  }

  @override
  Future<void> saveReadingProgress(ReadingProgressEntity progress) async {
    await localDatasource.saveReadingProgress(ReadingProgressModel.fromEntity(progress));
  }

  @override
  Future<void> addReadingSession(ReadingSessionEntity session) async {
    await localDatasource.addReadingSession(ReadingSessionModel.fromEntity(session));
  }

  @override
  Future<List<ReadingSessionEntity>> getReadingSessions({
    DateTime? from,
    DateTime? to,
    int? limit,
  }) async {
    final models = await localDatasource.getReadingSessions(
      from: from,
      to: to,
      limit: limit,
    );
    return models.map((m) => m.toEntity()).toList();
  }
}
