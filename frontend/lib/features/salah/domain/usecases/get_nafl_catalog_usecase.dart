import '../entities/nafl_prayer_entity.dart';
import '../repositories/salah_repository.dart';

class GetNaflCatalogUseCase {
  final SalahRepository _repository;

  const GetNaflCatalogUseCase(this._repository);

  Future<List<NaflPrayerEntity>> call() async {
    return _repository.getNaflCatalog();
  }
}
