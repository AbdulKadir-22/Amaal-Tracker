import 'package:flutter_test/flutter_test.dart';
import 'package:amaal_tracker/features/quran/domain/entities/ayah_entity.dart';
import 'package:amaal_tracker/features/quran/domain/usecases/get_ayah_usecase.dart';

import 'fake_quran_repository.dart';

void main() {
  late SharedFakeQuranRepository repository;
  late GetAyahUsecase usecase;

  setUp(() {
    repository = SharedFakeQuranRepository();
    repository.ayahs = [
      const AyahEntity(
        id: 1,
        surahId: 1,
        ayahNumber: 1,
        page: 1,
        juz: 1,
        hizb: 1,
        sajdah: false,
        textArabic: 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
        textClean: 'بسم الله الرحمن الرحيم',
        translation: 'In the name of Allah, the Entirely Merciful, the Especially Merciful.',
      ),
    ];
    usecase = GetAyahUsecase(repository);
  });

  group('GetAyahUsecase', () {
    test('rejects invalid surahId (< 1 or > 114)', () async {
      expect(() => usecase(0, 1), throwsArgumentError);
      expect(() => usecase(-1, 1), throwsArgumentError);
      expect(() => usecase(115, 1), throwsArgumentError);
    });

    test('rejects invalid ayahNumber (<= 0)', () async {
      expect(() => usecase(1, 0), throwsArgumentError);
      expect(() => usecase(1, -5), throwsArgumentError);
    });

    test('returns matching AyahEntity for valid surah and ayah', () async {
      final ayah = await usecase(1, 1);
      expect(ayah, isNotNull);
      expect(ayah!.surahId, 1);
      expect(ayah.ayahNumber, 1);
    });

    test('returns null when repository returns null for non-existent ayah', () async {
      final ayah = await usecase(1, 999);
      expect(ayah, isNull);
    });
  });
}
