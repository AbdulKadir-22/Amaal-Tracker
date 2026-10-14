import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/reading_progress_entity.dart';
import '../../domain/entities/reading_session_entity.dart';
import '../../domain/entities/surah_entity.dart';
import '../../domain/models/quran_completion_result.dart';
import '../../domain/models/reading_statistics_result.dart';
import '../../domain/models/reading_streak_result.dart';
import '../../domain/usecases/calculate_quran_completion_usecase.dart';
import '../../domain/usecases/calculate_reading_streak_usecase.dart';
import '../../domain/usecases/get_reading_history_usecase.dart';
import '../../domain/usecases/get_reading_progress_usecase.dart';
import '../../domain/usecases/get_reading_statistics_usecase.dart';
import '../../domain/usecases/get_surahs_usecase.dart';

enum ProgressTab {
  history,
  completion,
}

class ReadingProgressState {
  final ReadingProgressEntity? progress;
  final ReadingStreakResult streak;
  final ReadingStatisticsResult statistics;
  final QuranCompletionResult completion;
  final List<ReadingSessionEntity> recentSessions;
  final List<SurahEntity> surahs;
  final ProgressTab selectedTab;
  final int sessionsLimit;
  final bool hasMoreSessions;
  final bool isLoading;
  final String? errorMessage;

  const ReadingProgressState({
    this.progress,
    this.streak = const ReadingStreakResult(),
    this.statistics = const ReadingStatisticsResult(),
    this.completion = const QuranCompletionResult(),
    this.recentSessions = const [],
    this.surahs = const [],
    this.selectedTab = ProgressTab.history,
    this.sessionsLimit = 30,
    this.hasMoreSessions = false,
    this.isLoading = false,
    this.errorMessage,
  });

  String lookupSurahName(int surahId) {
    for (final s in surahs) {
      if (s.id == surahId) {
        return s.nameTransliteration.isNotEmpty ? s.nameTransliteration : s.nameEnglish;
      }
    }
    return 'Surah $surahId';
  }

  ReadingProgressState copyWith({
    ReadingProgressEntity? progress,
    ReadingStreakResult? streak,
    ReadingStatisticsResult? statistics,
    QuranCompletionResult? completion,
    List<ReadingSessionEntity>? recentSessions,
    List<SurahEntity>? surahs,
    ProgressTab? selectedTab,
    int? sessionsLimit,
    bool? hasMoreSessions,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ReadingProgressState(
      progress: progress ?? this.progress,
      streak: streak ?? this.streak,
      statistics: statistics ?? this.statistics,
      completion: completion ?? this.completion,
      recentSessions: recentSessions ?? this.recentSessions,
      surahs: surahs ?? this.surahs,
      selectedTab: selectedTab ?? this.selectedTab,
      sessionsLimit: sessionsLimit ?? this.sessionsLimit,
      hasMoreSessions: hasMoreSessions ?? this.hasMoreSessions,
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
  final CalculateQuranCompletionUsecase? _calculateCompletionUsecase;
  final GetSurahsUsecase? _getSurahsUsecase;

  List<ReadingSessionEntity> _allSessions = [];

  ReadingProgressNotifier({
    required GetReadingProgressUsecase getProgressUsecase,
    required GetReadingHistoryUsecase getHistoryUsecase,
    required CalculateReadingStreakUsecase calculateStreakUsecase,
    required GetReadingStatisticsUsecase getStatisticsUsecase,
    CalculateQuranCompletionUsecase? calculateCompletionUsecase,
    GetSurahsUsecase? getSurahsUsecase,
  })  : _getProgressUsecase = getProgressUsecase,
        _getHistoryUsecase = getHistoryUsecase,
        _calculateStreakUsecase = calculateStreakUsecase,
        _getStatisticsUsecase = getStatisticsUsecase,
        _calculateCompletionUsecase = calculateCompletionUsecase,
        _getSurahsUsecase = getSurahsUsecase,
        super(const ReadingProgressState()) {
    load();
  }

  Future<void> load() async {
    state = state.copyWith(isLoading: true, clearError: true);
    await _fetchData();
  }

  Future<void> refresh() async {
    if (state.isLoading) return;
    await _fetchData();
  }

  void setTab(ProgressTab tab) {
    state = state.copyWith(selectedTab: tab);
  }

  void loadMoreSessions() {
    if (_allSessions.length <= state.sessionsLimit) return;
    final nextLimit = state.sessionsLimit + 20;
    final paged = _allSessions.take(nextLimit).toList();
    state = state.copyWith(
      sessionsLimit: nextLimit,
      recentSessions: paged,
      hasMoreSessions: _allSessions.length > nextLimit,
    );
  }

  Future<void> _fetchData() async {
    try {
      final results = await Future.wait([
        _getProgressUsecase(),
        _getHistoryUsecase(),
        _getSurahsUsecase?.call() ?? Future.value(<SurahEntity>[]),
      ]);

      final progress = results[0] as ReadingProgressEntity;
      _allSessions = results[1] as List<ReadingSessionEntity>;
      final surahs = results[2] as List<SurahEntity>;

      final streak = _calculateStreakUsecase.calculate(_allSessions);
      final stats = _getStatisticsUsecase.calculate(
        _allSessions,
        totalAyahsRead: progress.totalAyahsRead,
      );

      final completion = _calculateCompletionUsecase != null
          ? _calculateCompletionUsecase.calculate(sessionList: _allSessions, surahs: surahs)
          : QuranCompletionResult(
              uniqueAyahsRead: progress.totalAyahsRead,
              totalAyahs: 6236,
            );

      final recent = _allSessions.take(state.sessionsLimit).toList();

      if (!mounted) return;
      state = state.copyWith(
        progress: progress,
        streak: streak,
        statistics: stats,
        completion: completion,
        recentSessions: recent,
        surahs: surahs,
        hasMoreSessions: _allSessions.length > state.sessionsLimit,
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
