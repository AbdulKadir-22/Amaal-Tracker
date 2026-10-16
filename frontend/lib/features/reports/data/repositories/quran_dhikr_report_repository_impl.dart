import '../../../quran/domain/entities/reading_session_entity.dart';
import '../../../quran/domain/entities/surah_entity.dart';
import '../../../quran/domain/repositories/quran_repository.dart';
import '../../../quran/domain/usecases/calculate_quran_completion_usecase.dart';
import '../../../quran/domain/usecases/calculate_reading_streak_usecase.dart';
import '../../../zikr/domain/entities/zikr_history_entity.dart';
import '../../../zikr/domain/repositories/zikr_repository.dart';
import '../../domain/models/daily_dhikr_count.dart';
import '../../domain/models/dhikr_progress_summary.dart';
import '../../domain/models/quran_progress_summary.dart';
import '../../domain/models/recent_reading_day.dart';
import '../../domain/models/report_date_range.dart';
import '../../domain/models/report_period.dart';
import '../../domain/repositories/quran_dhikr_report_repository.dart';
import '../../domain/usecases/calculate_dhikr_streak_usecase.dart';
import '../reports_completion_policy.dart';

/// Implementation of [QuranDhikrReportRepository] querying Quran and Zikr modules.
class QuranDhikrReportRepositoryImpl implements QuranDhikrReportRepository {
  final QuranRepository _quranRepository;
  final ZikrRepository _zikrRepository;
  final CalculateReadingStreakUsecase _quranStreakUsecase;
  final CalculateQuranCompletionUsecase _quranCompletionUsecase;
  final CalculateDhikrStreakUseCase _dhikrStreakUsecase;
  final DateTime Function() _clock;

  QuranDhikrReportRepositoryImpl({
    required QuranRepository quranRepository,
    required ZikrRepository zikrRepository,
    CalculateReadingStreakUsecase? quranStreakUsecase,
    CalculateQuranCompletionUsecase? quranCompletionUsecase,
    CalculateDhikrStreakUseCase? dhikrStreakUsecase,
    DateTime Function()? clock,
  })  : _quranRepository = quranRepository,
        _zikrRepository = zikrRepository,
        _quranStreakUsecase = quranStreakUsecase ?? CalculateReadingStreakUsecase(quranRepository),
        _quranCompletionUsecase = quranCompletionUsecase ?? CalculateQuranCompletionUsecase(quranRepository),
        _dhikrStreakUsecase = dhikrStreakUsecase ?? const CalculateDhikrStreakUseCase(),
        _clock = clock ?? DateTime.now;

  @override
  Future<QuranProgressSummary> getQuranSummary({
    required ReportPeriod period,
    DateTime? referenceDate,
  }) async {
    final now = referenceDate ?? _clock();
    final today = DateTime(now.year, now.month, now.day);
    final range = ReportDateRange.forPeriod(period, today);

    // Days elapsed in the period up to today
    final elapsedDays = range.days.where((d) => !d.isAfter(today)).length;
    final dailyGoal = ReportsCompletionPolicy.defaultQuranDailyPagesGoal;
    final pageTarget = dailyGoal * elapsedDays;

    // Fetch sessions and surahs in a bounded set of calls with safe fallbacks
    List<ReadingSessionEntity> allSessions = const [];
    List<SurahEntity> surahs = const [];

    try {
      allSessions = await _quranRepository.getReadingSessions();
    } catch (_) {
      // Degrade gracefully on error
    }

    try {
      surahs = await _quranRepository.getSurahs();
    } catch (_) {
      // Degrade gracefully on error
    }

    // Group ayahs by day and compute pages using canonical formula: (ayahs / 15.0).ceil()
    final ayahsByDate = <String, int>{};
    for (final s in allSessions) {
      final dStr = _dateKey(s.startedAt);
      ayahsByDate[dStr] = (ayahsByDate[dStr] ?? 0) + s.ayahsRead;
    }

    final pagesByDate = <String, int>{};
    for (final entry in ayahsByDate.entries) {
      pagesByDate[entry.key] = (entry.value / ReportsCompletionPolicy.ayahsPerPage).ceil();
    }

    // Pages in selected sub-period
    int pagesRead = 0;
    for (final d in range.days) {
      if (!d.isAfter(today)) {
        pagesRead += (pagesByDate[_dateKey(d)] ?? 0);
      }
    }

    final pagesToday = pagesByDate[_dateKey(today)] ?? 0;

    // Streak from Quran usecase
    final streakRes = _quranStreakUsecase.calculate(allSessions, referenceDate: today);
    final currentStreak = streakRes.currentStreak;

    // Juz completion from Quran usecase
    final completionRes = _quranCompletionUsecase.calculate(sessionList: allSessions, surahs: surahs);
    final juzCompleted = completionRes.juzCompletedCount;

    // Recent reading strip for current week (Mon to Sun)
    final weekRange = ReportDateRange.forPeriod(ReportPeriod.weekly, today);
    final recentDays = <RecentReadingDay>[];

    for (final d in weekRange.days) {
      final isToday = _isSameDay(d, today);
      final isFuture = d.isAfter(today);
      final dayPages = pagesByDate[_dateKey(d)] ?? 0;
      final goalMet = dayPages >= dailyGoal;

      recentDays.add(
        RecentReadingDay(
          date: d,
          pages: dayPages,
          isToday: isToday,
          isFuture: isFuture,
          goalMet: goalMet,
        ),
      );
    }

    return QuranProgressSummary(
      pagesRead: pagesRead,
      pageTarget: pageTarget,
      pagesToday: pagesToday,
      currentStreak: currentStreak,
      juzCompleted: juzCompleted,
      juzTotal: 30,
      recentDays: recentDays,
      hasTarget: pageTarget > 0,
    );
  }

  @override
  Future<DhikrProgressSummary> getDhikrSummary({
    required ReportPeriod period,
    DateTime? referenceDate,
  }) async {
    final now = referenceDate ?? _clock();
    final today = DateTime(now.year, now.month, now.day);
    final range = ReportDateRange.forPeriod(period, today);

    // Days elapsed in the period up to today
    final elapsedDays = range.days.where((d) => !d.isAfter(today)).length;

    int dailyGoal = ReportsCompletionPolicy.defaultDhikrDailyGoal;
    List<ZikrHistoryEntity> allHistory = const [];

    try {
      final g = await _zikrRepository.getDailyGoal();
      if (g > 0) dailyGoal = g;
    } catch (_) {}

    try {
      allHistory = await _zikrRepository.getAllHistory();
    } catch (_) {}

    final countTarget = dailyGoal * elapsedDays;

    int totalCount = 0;
    final countsByDate = <String, int>{};

    for (final h in allHistory) {
      totalCount += h.count;
      final dStr = _dateKey(h.timestamp);
      countsByDate[dStr] = (countsByDate[dStr] ?? 0) + h.count;
    }

    int countInPeriod = 0;
    for (final d in range.days) {
      if (!d.isAfter(today)) {
        countInPeriod += (countsByDate[_dateKey(d)] ?? 0);
      }
    }

    final todayCount = countsByDate[_dateKey(today)] ?? 0;

    // Streak calculation
    final streakRes = _dhikrStreakUsecase.call(
      history: allHistory,
      dailyGoal: dailyGoal,
      referenceDate: today,
    );
    final currentStreak = streakRes.currentStreak;

    // Last 7 days ending today (regardless of sub-period dropdown)
    final last7Days = <DailyDhikrCount>[];
    for (int i = 6; i >= 0; i--) {
      final d = today.subtract(Duration(days: i));
      final c = countsByDate[_dateKey(d)] ?? 0;
      final goalMet = dailyGoal > 0 ? c >= dailyGoal : c > 0;

      last7Days.add(
        DailyDhikrCount(
          date: d,
          count: c,
          isToday: i == 0,
          goalMet: goalMet,
        ),
      );
    }

    return DhikrProgressSummary(
      countInPeriod: countInPeriod,
      countTarget: countTarget,
      todayCount: todayCount,
      currentStreak: currentStreak,
      totalCount: totalCount,
      dailyGoal: dailyGoal,
      last7Days: last7Days,
      hasTarget: countTarget > 0,
    );
  }

  String _dateKey(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}
