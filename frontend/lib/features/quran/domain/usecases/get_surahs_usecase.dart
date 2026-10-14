import '../entities/surah_entity.dart';
import '../repositories/quran_repository.dart';

class GetSurahsUsecase {
  final QuranRepository repository;

  const GetSurahsUsecase(this.repository);

  Future<List<SurahEntity>> call({String? query}) async {
    final surahs = await repository.getSurahs();
    if (query == null || query.trim().isEmpty) {
      return surahs;
    }

    final cleanQuery = query.trim().toLowerCase();
    final queryNumber = int.tryParse(cleanQuery);

    return surahs.where((s) {
      if (queryNumber != null && s.id == queryNumber) {
        return true;
      }
      if (s.nameEnglish.toLowerCase().contains(cleanQuery)) {
        return true;
      }
      if (s.nameTransliteration.toLowerCase().contains(cleanQuery)) {
        return true;
      }
      if (s.nameArabic.contains(cleanQuery)) {
        return true;
      }
      return false;
    }).toList();
  }
}
