import '../repositories/salah_repository.dart';

class ToggleNaflFavoriteUseCase {
  final SalahRepository _repository;

  const ToggleNaflFavoriteUseCase(this._repository);

  Future<void> call(String prayerId) async {
    return _repository.toggleNaflFavorite(prayerId);
  }
}
