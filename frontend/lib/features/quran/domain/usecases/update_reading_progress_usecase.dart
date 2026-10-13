import '../entities/reading_progress_entity.dart';
import '../repositories/quran_repository.dart';

class UpdateReadingProgressUsecase {
  final QuranRepository repository;

  const UpdateReadingProgressUsecase(this.repository);

  Future<void> call({
    required int lastSurahId,
    required int lastAyahNumber,
    required int lastPage,
    required int lastJuz,
    int newAyahsReadDelta = 0,
    DateTime? updatedAt,
  }) async {
    final current = await repository.getReadingProgress();
    final currentTotal = current?.totalAyahsRead ?? 0;
    final delta = newAyahsReadDelta > 0 ? newAyahsReadDelta : 0;

    final updated = ReadingProgressEntity(
      lastSurahId: lastSurahId,
      lastAyahNumber: lastAyahNumber,
      lastPage: lastPage,
      lastJuz: lastJuz,
      totalAyahsRead: currentTotal + delta,
      updatedAt: updatedAt ?? DateTime.now(),
    );

    await repository.saveReadingProgress(updated);
  }
}
