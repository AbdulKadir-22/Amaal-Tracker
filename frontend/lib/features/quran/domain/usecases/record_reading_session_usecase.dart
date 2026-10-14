import '../entities/reading_session_entity.dart';
import '../repositories/quran_repository.dart';
import 'update_reading_progress_usecase.dart';

class RecordReadingSessionUsecase {
  final QuranRepository repository;
  final UpdateReadingProgressUsecase updateReadingProgressUsecase;

  const RecordReadingSessionUsecase({
    required this.repository,
    required this.updateReadingProgressUsecase,
  });

  Future<bool> call(ReadingSessionEntity session) async {
    // Session validation:
    // 1. durationSeconds must be at least 3 seconds
    // 2. ayahsRead must be > 0
    // 3. endedAt if present must be >= startedAt
    // 4. startAyah and endAyah sane (> 0, endAyah >= startAyah)
    if (session.durationSeconds < 3) {
      return false;
    }
    if (session.ayahsRead <= 0) {
      return false;
    }
    if (session.endedAt != null && session.endedAt!.isBefore(session.startedAt)) {
      return false;
    }
    if (session.startAyah <= 0 || session.endAyah < session.startAyah) {
      return false;
    }

    await repository.addReadingSession(session);

    // Look up page and juz for endAyah to update reading progress position accurately
    final page = await repository.getPageForAyah(session.surahId, session.endAyah) ?? 1;
    final ayah = await repository.getAyah(session.surahId, session.endAyah);
    final juz = ayah?.juz ?? 1;

    await updateReadingProgressUsecase(
      lastSurahId: session.surahId,
      lastAyahNumber: session.endAyah,
      lastPage: page,
      lastJuz: juz,
      newAyahsReadDelta: session.ayahsRead,
      updatedAt: session.endedAt ?? session.startedAt,
    );

    return true;
  }

  /// Records multiple sessions in order (for example, when a session spans multiple surahs).
  Future<List<bool>> recordSegments(List<ReadingSessionEntity> segments) async {
    final results = <bool>[];
    for (final s in segments) {
      results.add(await call(s));
    }
    return results;
  }
}
