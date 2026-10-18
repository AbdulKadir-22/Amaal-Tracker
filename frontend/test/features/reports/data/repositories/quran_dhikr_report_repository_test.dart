import 'package:flutter_test/flutter_test.dart';
import 'package:amaal_tracker/features/quran/domain/entities/reading_session_entity.dart';
import 'package:amaal_tracker/features/quran/domain/entities/surah_entity.dart';
import 'package:amaal_tracker/features/quran/domain/repositories/quran_repository.dart';
import 'package:amaal_tracker/features/reports/data/repositories/quran_dhikr_report_repository_impl.dart';
import 'package:amaal_tracker/features/reports/domain/models/report_period.dart';
import 'package:amaal_tracker/features/zikr/domain/entities/zikr_history_entity.dart';
import 'package:amaal_tracker/features/zikr/domain/repositories/zikr_repository.dart';

class _FakeQuranRepository implements QuranRepository {
  List<ReadingSessionEntity> sessions = [];

  @override
  Future<List<ReadingSessionEntity>> getReadingSessions({
    DateTime? from,
    DateTime? to,
    int? limit,
  }) async => sessions;

  @override
  Future<List<SurahEntity>> getSurahs() async => [];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeZikrRepository implements ZikrRepository {
  List<ZikrHistoryEntity> history = [];

  @override
  Future<List<ZikrHistoryEntity>> getAllHistory() async => history;

  @override
  Future<int> getDailyGoal() async => 100;

  @override
  Future<int> getAllTimeTotalDhikr() async => 0;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FailingQuranRepository implements QuranRepository {
  @override
  Future<List<ReadingSessionEntity>> getReadingSessions({
    DateTime? from,
    DateTime? to,
    int? limit,
  }) async =>
      throw Exception('Database query failed');

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  final fixedClock = DateTime(2025, 5, 10, 12, 0);

  group('QuranDhikrReportRepositoryImpl Tests', () {
    test('returns zero summary when repositories are empty', () async {
      final fakeQuran = _FakeQuranRepository();
      final fakeZikr = _FakeZikrRepository();

      final repo = QuranDhikrReportRepositoryImpl(
        quranRepository: fakeQuran,
        zikrRepository: fakeZikr,
        clock: () => fixedClock,
      );

      final qSummary = await repo.getQuranSummary(period: ReportPeriod.weekly);
      expect(qSummary.pagesRead, 0);
      expect(qSummary.pagesToday, 0);
      expect(qSummary.currentStreak, 0);
      expect(qSummary.recentDays.length, 7);

      final dSummary = await repo.getDhikrSummary(period: ReportPeriod.weekly);
      expect(dSummary.countInPeriod, 0);
      expect(dSummary.todayCount, 0);
      expect(dSummary.currentStreak, 0);
      expect(dSummary.totalCount, 0);
      expect(dSummary.last7Days.length, 7);
    });

    test('correctly calculates pages read using canonical (ayahs / 15.0).ceil()', () async {
      final fakeQuran = _FakeQuranRepository();
      fakeQuran.sessions = [
        ReadingSessionEntity(
          id: '1',
          startedAt: DateTime(2025, 5, 10, 10, 0), // Today
          durationSeconds: 300,
          ayahsRead: 30, // 30 / 15 = 2 pages
          surahId: 1,
          startAyah: 1,
          endAyah: 30,
        ),
        ReadingSessionEntity(
          id: '2',
          startedAt: DateTime(2025, 5, 9, 10, 0), // Yesterday
          durationSeconds: 500,
          ayahsRead: 45, // 45 / 15 = 3 pages
          surahId: 2,
          startAyah: 1,
          endAyah: 45,
        ),
      ];
      final fakeZikr = _FakeZikrRepository();

      final repo = QuranDhikrReportRepositoryImpl(
        quranRepository: fakeQuran,
        zikrRepository: fakeZikr,
        clock: () => fixedClock,
      );

      final qSummary = await repo.getQuranSummary(period: ReportPeriod.weekly);
      expect(qSummary.pagesRead, 5); // 2 + 3
      expect(qSummary.pagesToday, 2);
    });

    test('aggregates Dhikr history for total count and period count', () async {
      final fakeQuran = _FakeQuranRepository();
      final fakeZikr = _FakeZikrRepository();
      fakeZikr.history = [
        ZikrHistoryEntity(
          id: '1',
          zikrId: 'subhanallah',
          title: 'SubhanAllah',
          count: 100,
          targetCount: 100,
          timestamp: DateTime(2025, 5, 10, 10, 0), // Today
          date: '2025-05-10',
        ),
        ZikrHistoryEntity(
          id: '2',
          zikrId: 'alhamdulillah',
          title: 'Alhamdulillah',
          count: 200,
          targetCount: 100,
          timestamp: DateTime(2025, 5, 9, 15, 0), // Yesterday
          date: '2025-05-09',
        ),
        ZikrHistoryEntity(
          id: '3',
          zikrId: 'allahuakbar',
          title: 'AllahuAkbar',
          count: 500,
          targetCount: 100,
          timestamp: DateTime(2025, 1, 1, 12, 0), // Far in past (outside weekly)
          date: '2025-01-01',
        ),
      ];

      final repo = QuranDhikrReportRepositoryImpl(
        quranRepository: fakeQuran,
        zikrRepository: fakeZikr,
        clock: () => fixedClock,
      );

      final dSummary = await repo.getDhikrSummary(period: ReportPeriod.weekly);
      expect(dSummary.countInPeriod, 300); // 100 + 200
      expect(dSummary.todayCount, 100);
      expect(dSummary.totalCount, 800); // 100 + 200 + 500
    });

    test('failing Quran module degrades gracefully with zeros without crashing', () async {
      final failingQuran = _FailingQuranRepository();
      final fakeZikr = _FakeZikrRepository();

      final repo = QuranDhikrReportRepositoryImpl(
        quranRepository: failingQuran,
        zikrRepository: fakeZikr,
        clock: () => fixedClock,
      );

      final qSummary = await repo.getQuranSummary(period: ReportPeriod.weekly);
      expect(qSummary.pagesRead, 0);
      expect(qSummary.recentDays.length, 7);
    });
  });
}
