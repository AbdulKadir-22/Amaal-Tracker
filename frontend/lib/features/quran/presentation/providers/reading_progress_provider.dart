import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/reading_progress_entity.dart';
import '../../domain/entities/reading_session_entity.dart';
import '../../domain/models/reading_statistics_result.dart';
import '../../domain/models/reading_streak_result.dart';
import '../../domain/usecases/calculate_reading_streak_usecase.dart';
import '../../domain/usecases/get_reading_history_usecase.dart';
import '../../domain/usecases/get_reading_progress_usecase.dart';
import '../../domain/usecases/get_reading_statistics_usecase.dart';

class ReadingProgressState {
  final ReadingProgressEntity? progress;
  final ReadingStreakResult streak;
  final ReadingStatisticsResult statistics;
  final List<ReadingSessionEntity> recentSessions;
  final bool isLoading;
  final String? errorMessage;

  const ReadingProgressState({
    this.progress,
    this.streak = const ReadingStreakResult(),
    this.statistics = const ReadingStatisticsResult(),
    this.recentSessions = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  ReadingProgressState copyWith({
    ReadingProgressEntity? progress,
    ReadingStreakResult? streak,
    ReadingStatisticsResult? statistics,
    List<ReadingSessionEntity>? recentSessions,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ReadingProgressState(
      progress: progress ?? this.progress,
      streak: streak ?? this.streak,
      statistics: statistics ?? this.statistics,
      recentSessions: recentSessions ?? this.recentSessions,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class ReadingProgressNotifier extends StateNotifier<ReadingProgressState> {
  final GetReadingProgressUsecase _getProgressUsecase;
  final GetReadingHistoryUsecase _getHistoryUsecase;
  final CalculateReadingStreakUsecase _calculateStreakUsecase;
  final GetReadingStatisticsUsecase _getStatisticsUsecase;

  ReadingProgressNotifier({
    required GetReadingProgressUsecase getProgressUsecase,
    required GetReadingHistoryUsecase getHistoryUsecase,
    required CalculateReadingStreakUsecase calculateStreakUsecase,
    required GetReadingStatisticsUsecase getStatisticsUsecase,
  })  : _getProgressUsecase = getProgressUsecase,
        _getHistoryUsecase = getHistoryUsecase,
        _calculateStreakUsecase = calculateStreakUsecase,
        _getStatisticsUsecase = getStatisticsUsecase,
        super(const ReadingProgressState()) {
    load();
  }

  Future<void> load() async {
    state = state.copyWith(isLoading: true, clearError: true);
    await _fetchData();
  }

  Future<void> refresh() async {
    await _fetchData();
  }

  Future<void> _fetchData() async {
    try {
      final results = await Future.wait([
        _getProgressUsecase(),
        _getHistoryUsecase(),
      ]);

      final progress = results[0] as ReadingProgressEntity;
      final allSessions = results[1] as List<ReadingSessionEntity>;

      final streak = _calculateStreakUsecase.calculate(allSessions);
      final stats = _getStatisticsUsecase.calculate(
        allSessions,
        totalAyahsRead: progress.totalAyahsRead,
      );

      final recent = allSessions.take(20).toList();

      if (!mounted) return;
      state = state.copyWith(
        progress: progress,
        streak: streak,
        statistics: stats,
        recentSessions: recent,
        isLoading: false,
        clearError: true,
      );
    } catch (e) {
      if (!mounted) return;
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to load reading progress: $e',
      );
    }
  }
}
