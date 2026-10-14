import '../entities/reading_session_entity.dart';
import '../repositories/quran_repository.dart';

class GetReadingHistoryUsecase {
  final QuranRepository repository;

  const GetReadingHistoryUsecase(this.repository);

  Future<List<ReadingSessionEntity>> call({
    DateTime? from,
    DateTime? to,
    int? limit,
  }) async {
    return await repository.getReadingSessions(
      from: from,
      to: to,
      limit: limit,
    );
  }
}
