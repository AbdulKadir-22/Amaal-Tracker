import '../models/overall_streak_result.dart';
import '../repositories/reports_repository.dart';
import 'calculate_overall_streak_usecase.dart';

/// Pure usecase to get overall current and longest streaks.
class GetOverallStreakUseCase {
  final ReportsRepository _repository;
  final CalculateOverallStreakUseCase _calculateStreakUseCase;

  const GetOverallStreakUseCase({
    required ReportsRepository repository,
    CalculateOverallStreakUseCase calculateStreakUseCase =
        const CalculateOverallStreakUseCase(),
  })  : _repository = repository,
        _calculateStreakUseCase = calculateStreakUseCase;

  Future<OverallStreakResult> call({DateTime? referenceDate}) async {
    final stats = await _repository.getHistoricalDailyStats(referenceDate: referenceDate);
    return _calculateStreakUseCase(stats: stats, referenceDate: referenceDate);
  }
}
