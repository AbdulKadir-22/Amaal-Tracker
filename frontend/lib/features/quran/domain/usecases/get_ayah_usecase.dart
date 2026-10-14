import '../entities/ayah_entity.dart';
import '../repositories/quran_repository.dart';

class GetAyahUsecase {
  final QuranRepository repository;

  const GetAyahUsecase(this.repository);

  Future<AyahEntity?> call(int surahId, int ayahNumber) async {
    if (surahId < 1 || surahId > 114) {
      throw ArgumentError('Surah ID must be between 1 and 114, got $surahId');
    }
    if (ayahNumber < 1) {
      throw ArgumentError('Ayah number must be greater than 0, got $ayahNumber');
    }
    return repository.getAyah(surahId, ayahNumber);
  }
}
