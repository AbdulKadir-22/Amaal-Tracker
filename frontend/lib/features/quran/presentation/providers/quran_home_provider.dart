import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/ayah_entity.dart';
import '../../domain/entities/reading_progress_entity.dart';
import '../../domain/models/reading_streak_result.dart';
import '../../domain/usecases/calculate_reading_streak_usecase.dart';
import '../../domain/usecases/get_bookmarks_usecase.dart';
import '../../domain/usecases/get_reading_history_usecase.dart';
import '../../domain/usecases/get_reading_progress_usecase.dart';
import '../../domain/usecases/get_verse_of_the_day_usecase.dart';

class QuranHomeState {
  final ReadingProgressEntity? progress;
  final AyahEntity? verseOfTheDay;
  final ReadingStreakResult streak;
  final int todayAyahsCount;
  final int bookmarkCount;
  final bool isLoading;
  final String? errorMessage;

  const QuranHomeState({
    this.progress,
    this.verseOfTheDay,
    this.streak = const ReadingStreakResult(),
    this.todayAyahsCount = 0,
    this.bookmarkCount = 0,
    this.isLoading = false,
    this.errorMessage,
  });

  QuranHomeState copyWith({
    ReadingProgressEntity? progress,
    AyahEntity? verseOfTheDay,
    ReadingStreakResult? streak,
    int? todayAyahsCount,
    int? bookmarkCount,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return QuranHomeState(
      progress: progress ?? this.progress,
      verseOfTheDay: verseOfTheDay ?? this.verseOfTheDay,
      streak: streak ?? this.streak,
      todayAyahsCount: todayAyahsCount ?? this.todayAyahsCount,
      bookmarkCount: bookmarkCount ?? this.bookmarkCount,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class QuranHomeNotifier extends StateNotifier<QuranHomeState> {
  final GetReadingProgressUsecase _getProgressUsecase;
  final GetVerseOfTheDayUsecase _getVerseOfTheDayUsecase;
  final GetReadingHistoryUsecase _getReadingHistoryUsecase;
  final CalculateReadingStreakUsecase _calculateStreakUsecase;
  final GetBookmarksUsecase _getBookmarksUsecase;

  QuranHomeNotifier({
    required GetReadingProgressUsecase getProgressUsecase,
    required GetVerseOfTheDayUsecase getVerseOfTheDayUsecase,
    required GetReadingHistoryUsecase getReadingHistoryUsecase,
    required CalculateReadingStreakUsecase calculateStreakUsecase,
    required GetBookmarksUsecase getBookmarksUsecase,
  })  : _getProgressUsecase = getProgressUsecase,
        _getVerseOfTheDayUsecase = getVerseOfTheDayUsecase,
        _getReadingHistoryUsecase = getReadingHistoryUsecase,
        _calculateStreakUsecase = calculateStreakUsecase,
        _getBookmarksUsecase = getBookmarksUsecase,
        super(const QuranHomeState()) {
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
      final now = DateTime.now();
      final todayMidnight = DateTime(now.year, now.month, now.day);
      final tomorrowMidnight = todayMidnight.add(const Duration(days: 1));

      final results = await Future.wait([
        _getProgressUsecase(),
        _getVerseOfTheDayUsecase(date: now),
        _getReadingHistoryUsecase(),
        _getReadingHistoryUsecase(from: todayMidnight, to: tomorrowMidnight),
        _getBookmarksUsecase(),
      ]);

      final progress = results[0] as ReadingProgressEntity;
      final verse = results[1] as AyahEntity?;
      final allSessions = results[2] as List<dynamic>;
      final todaySessions = results[3] as List<dynamic>;
      final bookmarks = results[4] as List<dynamic>;

      final streak = _calculateStreakUsecase.calculate(
        allSessions.cast(),
        referenceDate: now,
      );

      final todayAyahs = todaySessions.fold<int>(
        0,
        (sum, s) => sum + (s.ayahsRead as int),
      );

      if (!mounted) return;
      state = state.copyWith(
        progress: progress,
        verseOfTheDay: verse,
        streak: streak,
        todayAyahsCount: todayAyahs,
        bookmarkCount: bookmarks.length,
        isLoading: false,
        clearError: true,
      );
    } catch (e) {
      if (!mounted) return;
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to load Quran home data: $e',
      );
    }
  }
}
