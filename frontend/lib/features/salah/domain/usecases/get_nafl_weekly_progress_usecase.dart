import '../repositories/salah_repository.dart';

class GetNaflWeeklyProgressUseCase {
  final SalahRepository _repository;

  const GetNaflWeeklyProgressUseCase(this._repository);

  Future<List<bool>> call({
    required String prayerId,
    required DateTime weekDate,
  }) async {
    return _repository.getNaflWeeklyProgress(prayerId, weekDate);
  }
}
