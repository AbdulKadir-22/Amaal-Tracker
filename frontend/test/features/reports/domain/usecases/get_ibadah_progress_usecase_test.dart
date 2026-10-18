import 'package:flutter_test/flutter_test.dart';
import 'package:amaal_tracker/features/reports/domain/models/daily_completion_stats.dart';
import 'package:amaal_tracker/features/reports/domain/models/ibadah_progress.dart';
import 'package:amaal_tracker/features/reports/domain/models/report_date_range.dart';
import 'package:amaal_tracker/features/reports/domain/models/report_period.dart';
import 'package:amaal_tracker/features/reports/domain/models/report_summary.dart';
import 'package:amaal_tracker/features/reports/domain/repositories/reports_repository.dart';
import 'package:amaal_tracker/features/reports/domain/usecases/get_ibadah_progress_usecase.dart';

class _FakeReportsRepository implements ReportsRepository {
  List<IbadahProgress> progressToReturn = [];

  @override
  Future<List<IbadahProgress>> getIbadahProgress(ReportDateRange range) async {
    return progressToReturn;
  }

  @override
  Future<List<DailyCompletionStats>> getDailyCompletionStats(ReportDateRange range) async {
    return [];
  }

  @override
  Future<ReportSummary> getReportSummary(ReportDateRange range) async {
    return ReportSummary(range: range);
  }

  @override
  Future<List<DailyCompletionStats>> getHistoricalDailyStats({
    DateTime? referenceDate,
    int days = 365,
  }) async => const [];
}


void main() {
  group('GetIbadahProgressUseCase', () {
    late _FakeReportsRepository repository;
    late GetIbadahProgressUseCase useCase;

    setUp(() {
      repository = _FakeReportsRepository();
      useCase = GetIbadahProgressUseCase(repository);
    });

    test('always returns five items in fixed canonical order', () async {
      final range = ReportDateRange.forPeriod(ReportPeriod.daily, DateTime(2026, 10, 15));

      // Repository returns full list out-of-order
      repository.progressToReturn = [
        const IbadahProgress(
          type: IbadahType.habits,
          completed: 3,
          target: 4,
          unit: IbadahUnit.habits,
        ),
        const IbadahProgress(
          type: IbadahType.salah,
          completed: 4,
          target: 5,
          unit: IbadahUnit.prayers,
        ),
        const IbadahProgress(
          type: IbadahType.dhikr,
          completed: 320,
          target: 500,
          unit: IbadahUnit.count,
        ),
        const IbadahProgress(
          type: IbadahType.duas,
          completed: 3,
          target: 5,
          unit: IbadahUnit.duas,
        ),
        const IbadahProgress(
          type: IbadahType.quran,
          completed: 12,
          target: 20,
          unit: IbadahUnit.pages,
        ),
      ];

      final result = await useCase(range);

      expect(result.length, equals(5));
      expect(result[0].type, equals(IbadahType.salah));
      expect(result[1].type, equals(IbadahType.quran));
      expect(result[2].type, equals(IbadahType.dhikr));
      expect(result[3].type, equals(IbadahType.duas));
      expect(result[4].type, equals(IbadahType.habits));

      expect(result[0].completed, equals(4));
      expect(result[1].completed, equals(12));
    });

    test('fills missing ibadah types with zero defaults', () async {
      final range = ReportDateRange.forPeriod(ReportPeriod.daily, DateTime(2026, 10, 15));

      // Only Salah provided by repo
      repository.progressToReturn = [
        const IbadahProgress(
          type: IbadahType.salah,
          completed: 5,
          target: 5,
          unit: IbadahUnit.prayers,
        ),
      ];

      final result = await useCase(range);

      expect(result.length, equals(5));
      expect(result[0].type, equals(IbadahType.salah));
      expect(result[0].completed, equals(5));

      expect(result[1].type, equals(IbadahType.quran));
      expect(result[1].completed, equals(0));
      expect(result[1].unit, equals(IbadahUnit.pages));

      expect(result[2].type, equals(IbadahType.dhikr));
      expect(result[2].completed, equals(0));
      expect(result[2].unit, equals(IbadahUnit.count));

      expect(result[3].type, equals(IbadahType.duas));
      expect(result[3].completed, equals(0));
      expect(result[3].unit, equals(IbadahUnit.duas));

      expect(result[4].type, equals(IbadahType.habits));
      expect(result[4].completed, equals(0));
      expect(result[4].unit, equals(IbadahUnit.habits));
    });
  });
}
