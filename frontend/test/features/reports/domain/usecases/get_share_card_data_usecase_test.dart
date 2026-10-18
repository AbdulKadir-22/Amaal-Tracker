import 'package:flutter_test/flutter_test.dart';
import 'package:amaal_tracker/features/reports/domain/models/daily_completion_stats.dart';
import 'package:amaal_tracker/features/reports/domain/models/ibadah_progress.dart';
import 'package:amaal_tracker/features/reports/domain/models/report_date_range.dart';
import 'package:amaal_tracker/features/reports/domain/models/report_period.dart';
import 'package:amaal_tracker/features/reports/domain/models/share_options.dart';
import 'package:amaal_tracker/features/reports/domain/repositories/reports_repository.dart';
import 'package:amaal_tracker/features/reports/domain/usecases/calculate_overall_streak_usecase.dart';
import 'package:amaal_tracker/features/reports/domain/usecases/get_share_card_data_usecase.dart';

class _FakeReportsRepo implements ReportsRepository {
  final List<IbadahProgress> progress;
  final List<DailyCompletionStats> stats;

  _FakeReportsRepo({required this.progress, required this.stats});

  @override
  Future<List<IbadahProgress>> getIbadahProgress(ReportDateRange range) async => progress;

  @override
  Future<List<DailyCompletionStats>> getHistoricalDailyStats({
    DateTime? referenceDate,
    int days = 365,
  }) async => stats;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  group('GetShareCardDataUseCase', () {
    test('assembles card data with correct formats, streak, and period label', () async {
      final today = DateTime(2025, 5, 2);
      final repo = _FakeReportsRepo(
        progress: [
          const IbadahProgress(
            type: IbadahType.salah,
            completed: 5,
            target: 5,
            unit: IbadahUnit.prayers,
          ),
          const IbadahProgress(
            type: IbadahType.quran,
            completed: 12,
            target: 20,
            unit: IbadahUnit.pages,
          ),
          const IbadahProgress(
            type: IbadahType.dhikr,
            completed: 320,
            target: 500,
            unit: IbadahUnit.count,
          ),
          const IbadahProgress(
            type: IbadahType.habits,
            completed: 3,
            target: 3,
            unit: IbadahUnit.habits,
          ),
        ],
        stats: [
          DailyCompletionStats(
            date: today,
            completed: 10,
            skipped: 0,
          ),
          DailyCompletionStats(
            date: today.subtract(const Duration(days: 1)),
            completed: 10,
            skipped: 0,
          ),
        ],
      );

      final useCase = GetShareCardDataUseCase(
        repository: repo,
        calculateStreakUseCase: const CalculateOverallStreakUseCase(),
      );

      final cardData = await useCase(
        options: const ShareOptions(period: ReportPeriod.weekly),
        referenceDate: today,
      );

      expect(cardData.periodLabel, equals('This Week'));
      expect(cardData.salahText, equals('5 / 5'));
      expect(cardData.quranPagesText, equals('12'));
      expect(cardData.dhikrCountText, equals('320'));
      expect(cardData.habitsText, equals('3 / 3'));
      expect(cardData.currentStreak, equals(2));
    });

    test('handles missing targets and empty history gracefully without NaN', () async {
      final today = DateTime(2025, 5, 2);
      final repo = _FakeReportsRepo(
        progress: [],
        stats: [],
      );

      final useCase = GetShareCardDataUseCase(
        repository: repo,
      );

      final cardData = await useCase(
        options: const ShareOptions(period: ReportPeriod.daily),
        referenceDate: today,
      );

      expect(cardData.salahText, equals('0'));
      expect(cardData.quranPagesText, equals('0'));
      expect(cardData.dhikrCountText, equals('0'));
      expect(cardData.habitsText, equals('0'));
      expect(cardData.currentStreak, equals(0));
      expect(cardData.longestStreak, equals(0));
    });
  });
}
