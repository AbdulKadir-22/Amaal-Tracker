import '../entities/ayah_entity.dart';
import '../repositories/quran_repository.dart';

class GetSurahAyahsUsecase {
  final QuranRepository repository;

  const GetSurahAyahsUsecase(this.repository);

  Future<List<AyahEntity>> call(int surahId) async {
    if (surahId < 1 || surahId > 114) {
      throw ArgumentError.value(
        surahId,
        'surahId',
        'Surah ID must be between 1 and 114',
      );
    }
    return await repository.getAyahsBySurah(surahId);
  }
}
