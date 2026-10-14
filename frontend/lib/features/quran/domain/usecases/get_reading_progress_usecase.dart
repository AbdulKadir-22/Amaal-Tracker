import '../entities/reading_progress_entity.dart';
import '../repositories/quran_repository.dart';

class GetReadingProgressUsecase {
  final QuranRepository repository;

  const GetReadingProgressUsecase(this.repository);

  Future<ReadingProgressEntity> call() async {
    final progress = await repository.getReadingProgress();
    if (progress != null) {
      return progress;
    }

    return ReadingProgressEntity(
      lastSurahId: 1,
      lastAyahNumber: 1,
      lastPage: 1,
      lastJuz: 1,
      totalAyahsRead: 0,
      updatedAt: DateTime.now(),
    );
  }
}
