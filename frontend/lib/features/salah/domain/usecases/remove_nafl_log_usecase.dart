import '../repositories/salah_repository.dart';

class RemoveNaflLogUseCase {
  final SalahRepository _repository;

  const RemoveNaflLogUseCase(this._repository);

  Future<void> call({
    required String prayerId,
    required String dateKey,
  }) async {
    return _repository.removeNaflLog(prayerId, dateKey);
  }
}
