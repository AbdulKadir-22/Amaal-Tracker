import 'package:flutter_test/flutter_test.dart';
import 'package:amaal_tracker/features/quran/domain/entities/reading_session_entity.dart';
import 'package:amaal_tracker/features/quran/domain/entities/surah_entity.dart';
import 'package:amaal_tracker/features/quran/domain/usecases/calculate_quran_completion_usecase.dart';

import 'fake_quran_repository.dart';

void main() {
  late SharedFakeQuranRepository repository;
  late CalculateQuranCompletionUsecase usecase;

  setUp(() {
    repository = SharedFakeQuranRepository();
    usecase = CalculateQuranCompletionUsecase(repository);
  });

  group('CalculateQuranCompletionUsecase - Interval Merging', () {
    test('overlapping intervals merge into single continuous range', () {
      final intervals = [
        (start: 1, end: 10),
        (start: 5, end: 15),
      ];
      final merged = CalculateQuranCompletionUsecase.mergeIntervals(intervals);
      expect(merged.length, 1);
      expect(merged.first.start, 1);
      expect(merged.first.end, 15);
    });

    test('adjacent intervals merge into single range', () {
      final intervals = [
        (start: 1, end: 10),
        (start: 11, end: 20),
      ];
      final merged = CalculateQuranCompletionUsecase.mergeIntervals(intervals);
      expect(merged.length, 1);
      expect(merged.first.start, 1);
      expect(merged.first.end, 20);
    });

    test('disjoint intervals remain separate', () {
      final intervals = [
        (start: 1, end: 10),
        (start: 20, end: 30),
      ];
      final merged = CalculateQuranCompletionUsecase.mergeIntervals(intervals);
      expect(merged.length, 2);
      expect(merged[0], (start: 1, end: 10));
      expect(merged[1], (start: 20, end: 30));
    });

    test('re-reading exact same ayahs does not inflate unique count', () {
      const surahs = [
        SurahEntity(
          id: 1,
          nameArabic: 'الفاتحة',
          nameEnglish: 'The Opening',
          nameTransliteration: 'Al-Fatihah',
          ayahCount: 7,
          revelationType: 'Meccan',
          startPage: 1,
        ),
      ];

      final sessions = [
        ReadingSessionEntity(
          id: 's1',
          startedAt: DateTime.now().subtract(const Duration(hours: 2)),
          endedAt: DateTime.now().subtract(const Duration(hours: 1, minutes: 50)),
          surahId: 1,
          startAyah: 1,
          endAyah: 7,
          ayahsRead: 7,
          durationSeconds: 600,
        ),
        ReadingSessionEntity(
          id: 's2',
          startedAt: DateTime.now().subtract(const Duration(minutes: 30)),
          endedAt: DateTime.now(),
          surahId: 1,
          startAyah: 1,
          endAyah: 7,
          ayahsRead: 7,
          durationSeconds: 600,
        ),
      ];

      final result = usecase.calculate(sessionList: sessions, surahs: surahs);
      expect(result.uniqueAyahsRead, 7);
      expect(result.surahsReadCount, 1);
      expect(result.overallPercentage, 1.0);
    });
  });
}
