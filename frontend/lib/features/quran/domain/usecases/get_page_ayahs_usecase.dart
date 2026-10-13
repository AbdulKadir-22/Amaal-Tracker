import '../entities/ayah_entity.dart';
import '../repositories/quran_repository.dart';

class GetPageAyahsUsecase {
  final QuranRepository repository;

  const GetPageAyahsUsecase(this.repository);

  Future<List<AyahEntity>> call(int pageNumber) async {
    if (pageNumber < 1 || pageNumber > 604) {
      throw ArgumentError.value(
        pageNumber,
        'pageNumber',
        'Page number must be between 1 and 604',
      );
    }
    return await repository.getAyahsByPage(pageNumber);
  }
}
