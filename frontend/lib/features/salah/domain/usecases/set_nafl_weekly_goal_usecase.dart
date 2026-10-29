import '../repositories/salah_repository.dart';

class SetNaflWeeklyGoalUseCase {
  final SalahRepository _repository;

  const SetNaflWeeklyGoalUseCase(this._repository);

  Future<void> call({
    required String prayerId,
    required int? goalDays,
  }) async {
    return _repository.setNaflWeeklyGoal(prayerId, goalDays);
  }
}
