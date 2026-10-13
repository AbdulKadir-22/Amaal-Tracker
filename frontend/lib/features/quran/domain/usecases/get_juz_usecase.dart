import '../entities/ayah_entity.dart';
import '../entities/juz_entity.dart';
import '../repositories/quran_repository.dart';

class GetJuzUsecase {
  final QuranRepository repository;

  const GetJuzUsecase(this.repository);

  Future<List<JuzEntity>> getJuzList() async {
    return await repository.getJuzList();
  }

  Future<List<AyahEntity>> call(int juzNumber) async {
    if (juzNumber < 1 || juzNumber > 30) {
      throw ArgumentError.value(
        juzNumber,
        'juzNumber',
        'Juz number must be between 1 and 30',
      );
    }
    return await repository.getAyahsByJuz(juzNumber);
  }
}
