import '../entities/ayah_entity.dart';
import '../repositories/quran_repository.dart';

class GetVerseOfTheDayUsecase {
  final QuranRepository repository;

  static const int totalAyahs = 6236;

  const GetVerseOfTheDayUsecase(this.repository);

  static int getAyahIndexForDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    final dateStr = '$y-$m-$d';

    // FNV-1a 32-bit hash on date string
    int hash = 0x811c9dc5;
    for (int i = 0; i < dateStr.length; i++) {
      hash ^= dateStr.codeUnitAt(i);
      hash = (hash * 0x01000193) & 0xFFFFFFFF;
    }

    return (hash.abs() % totalAyahs) + 1;
  }

  Future<AyahEntity?> call({DateTime? date}) async {
    final targetDate = date ?? DateTime.now();
    final ayahIndex = getAyahIndexForDate(targetDate);
    return await repository.getAyahById(ayahIndex);
  }
}
