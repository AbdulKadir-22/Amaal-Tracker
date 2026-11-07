import 'package:flutter_test/flutter_test.dart';
import 'package:amaal_tracker/features/dua/domain/entities/category_entity.dart';
import 'package:amaal_tracker/features/dua/domain/entities/custom_dua_entity.dart';
import 'package:amaal_tracker/features/dua/domain/entities/dua_entity.dart';
import 'package:amaal_tracker/features/dua/domain/repositories/dua_repository.dart';
import 'package:amaal_tracker/features/habits/domain/entities/habit_entity.dart';
import 'package:amaal_tracker/features/habits/domain/entities/habit_log_entity.dart';
import 'package:amaal_tracker/features/habits/domain/enums/habit_frequency.dart';
import 'package:amaal_tracker/features/habits/domain/enums/habit_log_status.dart';
import 'package:amaal_tracker/features/habits/domain/repositories/habit_repository.dart';
import 'package:amaal_tracker/features/quran/domain/entities/ayah_entity.dart';
import 'package:amaal_tracker/features/quran/domain/entities/bookmark_entity.dart';
import 'package:amaal_tracker/features/quran/domain/entities/juz_entity.dart';
import 'package:amaal_tracker/features/quran/domain/entities/reading_progress_entity.dart';
import 'package:amaal_tracker/features/quran/domain/entities/reading_session_entity.dart';
import 'package:amaal_tracker/features/quran/domain/entities/surah_entity.dart';
import 'package:amaal_tracker/features/quran/domain/repositories/quran_repository.dart';
import 'package:amaal_tracker/features/reports/data/datasources/reports_local_datasource.dart';
import 'package:amaal_tracker/features/reports/data/repositories/reports_repository_impl.dart';
import 'package:amaal_tracker/features/reports/domain/models/ibadah_progress.dart';
import 'package:amaal_tracker/features/reports/domain/models/report_date_range.dart';
import 'package:amaal_tracker/features/reports/domain/models/report_period.dart';
import 'package:amaal_tracker/features/salah/data/models/daily_prayer_log.dart';
import 'package:amaal_tracker/features/salah/data/models/prayer_entry.dart';
import 'package:amaal_tracker/features/salah/data/models/prayer_status.dart';
import 'package:amaal_tracker/features/salah/data/models/prayer_type.dart';
import 'package:amaal_tracker/features/salah/domain/entities/nafl_log_entity.dart';
import 'package:amaal_tracker/features/salah/domain/entities/nafl_prayer_entity.dart';
import 'package:amaal_tracker/features/salah/domain/entities/nafl_user_pref_entity.dart';
import 'package:amaal_tracker/features/salah/domain/models/streak_result.dart';
import 'package:amaal_tracker/features/salah/domain/repositories/salah_repository.dart';
import 'package:amaal_tracker/features/zikr/domain/entities/zikr_entity.dart';
import 'package:amaal_tracker/features/zikr/domain/entities/zikr_history_entity.dart';
import 'package:amaal_tracker/features/zikr/domain/entities/zikr_reminder_entity.dart';
import 'package:amaal_tracker/features/zikr/domain/repositories/zikr_repository.dart';

// --- FAKE REPOSITORIES ---

class _FakeSalahRepository implements SalahRepository {
  List<DailyPrayerLog> logs = [];
  Map<String, PrayerEntry> entries = {};
  int getLogsInRangeCalls = 0;

  @override
  Future<List<DailyPrayerLog>> getLogsInRange(DateTime start, DateTime end) async {
    getLogsInRangeCalls++;
    final normStart = DateTime(start.year, start.month, start.day);
    final normEnd = DateTime(end.year, end.month, end.day);
    return logs.where((l) {
      final d = DateTime(l.date.year, l.date.month, l.date.day);
      return !d.isBefore(normStart) && !d.isAfter(normEnd);
    }).toList();
  }

  @override
  Future<PrayerEntry?> getPrayerEntry(String id) async => entries[id];

  @override
  Future<List<PrayerEntry>> getTodayPrayers({double? latitude, double? longitude}) async => [];

  @override
  Future<StreakResult> getCurrentStreakState() async => const StreakResult(currentStreak: 0, longestStreak: 0);

  @override
  Future<bool> isTodayPeriodMode() async => false;

  @override
  Future<void> updatePrayerStatus(String id, PrayerStatus status, {List? components, bool? isReminderEnabled}) async {}

  @override
  Future<List<NaflPrayerEntity>> getNaflCatalog() async => [];

  @override
  Future<NaflPrayerEntity?> getNaflPrayer(String id) async => null;

  @override
  Future<NaflLogEntity?> getNaflLog(String prayerId, String dateKey) async => null;

  @override
  Future<Map<String, NaflLogEntity>> getTodayNaflLogs(String dateKey) async => {};

  @override
  Future<void> logNaflPrayer({required String prayerId, required String dateKey, required int rakat, String? note}) async {}

  @override
  Future<void> removeNaflLog(String prayerId, String dateKey) async {}

  @override
  Future<NaflUserPrefEntity> getNaflUserPref(String prayerId) async => NaflUserPrefEntity(prayerId: prayerId);

  @override
  Future<void> toggleNaflFavorite(String prayerId) async {}

  @override
  Future<void> setNaflWeeklyGoal(String prayerId, int? goalDays) async {}

  @override
  Future<List<bool>> getNaflWeeklyProgress(String prayerId, DateTime weekDate) async => List.filled(7, false);
}

class _FakeQuranRepository implements QuranRepository {
  List<ReadingSessionEntity> sessions = [];

  @override
  Future<List<ReadingSessionEntity>> getReadingSessions({DateTime? from, DateTime? to, int? limit}) async {
    return sessions.where((s) {
      if (from != null && s.startedAt.isBefore(from)) return false;
      if (to != null && s.startedAt.isAfter(to)) return false;
      return true;
    }).toList();
  }

  @override
  Future<void> addBookmark(BookmarkEntity bookmark) async {}
  @override
  Future<void> addReadingSession(ReadingSessionEntity session) async {}
  @override
  Future<AyahEntity?> getAyah(int surahId, int ayahNumber) async => null;
  @override
  Future<AyahEntity?> getAyahById(int id) async => null;
  @override
  Future<List<AyahEntity>> getAyahsByJuz(int juz) async => [];
  @override
  Future<List<AyahEntity>> getAyahsByPage(int page) async => [];
  @override
  Future<List<AyahEntity>> getAyahsBySurah(int surahId) async => [];
  @override
  Future<List<BookmarkEntity>> getBookmarks() async => [];
  @override
  Future<List<JuzEntity>> getJuzList() async => [];
  @override
  Future<int?> getPageForAyah(int surahId, int ayahNumber) async => null;
  @override
  Future<ReadingProgressEntity?> getReadingProgress() async => null;
  @override
  Future<SurahEntity?> getSurahById(int id) async => null;
  @override
  Future<List<SurahEntity>> getSurahs() async => [];
  @override
  Future<bool> isBookmarked(int surahId, int ayahNumber) async => false;
  @override
  Future<void> removeBookmark(String id) async {}
  @override
  Future<void> saveReadingProgress(ReadingProgressEntity progress) async {}
  @override
  Future<List<SurahEntity>> searchSurahs(String query) async => [];
}

class _FakeZikrRepository implements ZikrRepository {
  List<ZikrHistoryEntity> history = [];
  int dailyGoal = 500;

  @override
  Future<List<ZikrHistoryEntity>> getAllHistory() async => history;
  @override
  Future<int> getDailyGoal() async => dailyGoal;

  @override
  Future<void> addCustomZikr(ZikrEntity zikr) async {}
  @override
  Future<void> addReminder(ZikrReminderEntity reminder) async {}
  @override
  Future<void> deleteCustomZikr(String id) async {}
  @override
  Future<void> deleteReminder(String id) async {}
  @override
  Future<List<ZikrEntity>> getAllZikrs() async => [];
  @override
  Future<int> getAllTimeTotalDhikr() async => 0;
  @override
  Future<List<ZikrEntity>> getCustomZikrs() async => [];
  @override
  Future<double> getDailyGoalPercentage() async => 0;
  @override
  Future<List<ZikrEntity>> getDefaultZikrs() async => [];
  @override
  Future<List<ZikrHistoryEntity>> getHistoryForDate(DateTime date) async => [];
  @override
  Future<List<ZikrHistoryEntity>> getHistoryForZikr(String zikrId) async => [];
  @override
  Future<List<ZikrReminderEntity>> getReminders() async => [];
  @override
  Future<int> getStreakDays() async => 0;
  @override
  Future<int> getTodayTotalDhikr() async => 0;
  @override
  Future<void> incrementCount(String zikrId) async {}
  @override
  Future<void> resetCount(String zikrId) async {}
  @override
  Future<void> setCount(String zikrId, int count) async {}
  @override
  Future<void> toggleReminder(String id, bool enabled) async {}
  @override
  Future<void> undoLastIncrement(String zikrId) async {}
  @override
  Future<void> updateReminder(ZikrReminderEntity reminder) async {}
  @override
  Future<void> updateTarget(String zikrId, int newTarget) async {}
  @override
  Future<void> updateZikrCount(String id, int newCount) async {}
  @override
  Future<ZikrEntity?> getZikrById(String id) async => null;
}

class _FakeDuaRepository implements DuaRepository {
  @override
  Future<String> createCustomDua(CustomDuaEntity dua) async => 'custom_1';
  @override
  Future<void> deleteCustomDua(String id) async {}
  @override
  Future<List<DuaEntity>> getBookmarkedDuas() async => [];
  @override
  Future<List<CategoryEntity>> getCategories() async => [];
  @override
  Future<List<CustomDuaEntity>> getCustomDuas() async => [];
  @override
  Future<DuaEntity?> getDuaById(String id) async => null;
  @override
  Future<List<DuaEntity>> getDuas() async => [];
  @override
  Future<List<DuaEntity>> getFavoriteDuas() async => [];
  @override
  Future<DateTime?> getLastRecitedAt(String duaId, {bool isCustom = false}) async => null;
  @override
  Future<List<DuaEntity>> getRecentlyRead({int limit = 3}) async => [];
  @override
  Future<int> getRecitationStreak(String duaId, {bool isCustom = false}) async => 0;
  @override
  Future<void> recordDuaRecitation(String duaId, {bool isCustom = false}) async {}
  @override
  Future<List<DuaEntity>> searchDuas(String query) async => [];
  @override
  Future<void> toggleBookmark(String duaId, {bool isCustom = false}) async {}
  @override
  Future<void> toggleFavorite(String duaId, {bool isCustom = false}) async {}
  @override
  Future<void> updateCustomDua(CustomDuaEntity dua) async {}
}

class _FakeHabitRepository implements HabitRepository {
  List<HabitEntity> habits = [];
  List<HabitLogEntity> logs = [];

  @override
  Future<List<HabitEntity>> getAllHabits() async => habits;
  @override
  Future<List<HabitEntity>> getActiveHabits() async => habits.where((h) => !h.isArchived).toList();
  @override
  Future<List<HabitLogEntity>> getLogsForDateRange(DateTime start, DateTime end) async {
    final normStart = DateTime(start.year, start.month, start.day);
    final normEnd = DateTime(end.year, end.month, end.day);
    return logs.where((l) {
      final d = DateTime(l.date.year, l.date.month, l.date.day);
      return !d.isBefore(normStart) && !d.isAfter(normEnd);
    }).toList();
  }

  @override
  Future<void> archiveHabit(String id) async {}
  @override
  Future<void> createHabit(HabitEntity habit) async {}
  @override
  Future<void> deleteHabit(String id) async {}
  @override
  Future<HabitEntity?> getHabitById(String id) async => null;
  @override
  Future<HabitLogEntity?> getLogForHabitAndDate(String habitId, DateTime date) async => null;
  @override
  Future<List<HabitLogEntity>> getLogsForHabit(String habitId) async => [];
  @override
  Future<void> logHabit(HabitLogEntity log) async {}
  @override
  Future<void> unarchiveHabit(String id) async {}
  @override
  Future<void> unlogHabit(String habitId, DateTime date) async {}
  @override
  Future<void> updateHabit(HabitEntity habit) async {}
}

void main() {
  group('Reports Data Layer Tests', () {
    late _FakeSalahRepository salahRepo;
    late _FakeQuranRepository quranRepo;
    late _FakeZikrRepository zikrRepo;
    late _FakeDuaRepository duaRepo;
    late _FakeHabitRepository habitRepo;
    late ReportsLocalDataSourceImpl dataSource;
    late ReportsRepositoryImpl repository;

    final fixedNow = DateTime(2026, 10, 15, 12, 0); // Thursday

    setUp(() {
      salahRepo = _FakeSalahRepository();
      quranRepo = _FakeQuranRepository();
      zikrRepo = _FakeZikrRepository();
      duaRepo = _FakeDuaRepository();
      habitRepo = _FakeHabitRepository();

      dataSource = ReportsLocalDataSourceImpl(
        salahRepository: salahRepo,
        quranRepository: quranRepo,
        zikrRepository: zikrRepo,
        duaRepository: duaRepo,
        habitRepository: habitRepo,
        clock: () => fixedNow,
      );

      repository = ReportsRepositoryImpl(localDataSource: dataSource);
    });

    test('Empty data: all zeros, 5 progress items in fixed order, one entry per day', () async {
      final range = ReportDateRange.forPeriod(ReportPeriod.weekly, fixedNow);

      final summary = await repository.getReportSummary(range);
      final progress = await repository.getIbadahProgress(range);
      final dailyStats = await repository.getDailyCompletionStats(range);

      // 7 daily stats entries for weekly
      expect(dailyStats.length, equals(7));

      // 5 progress items in exact order
      expect(progress.length, equals(5));
      expect(progress[0].type, equals(IbadahType.salah));
      expect(progress[1].type, equals(IbadahType.quran));
      expect(progress[2].type, equals(IbadahType.dhikr));
      expect(progress[3].type, equals(IbadahType.duas));
      expect(progress[4].type, equals(IbadahType.habits));

      expect(progress.every((p) => p.completed == 0), isTrue);

      // Salah target: 4 elapsed days (Mon, Tue, Wed, Thu) * 5 = 20
      expect(progress[0].target, equals(20));

      // Summary checks
      expect(summary.completed, equals(0));
      expect(summary.total > 0, isTrue); // Missed/pending items exist from fard prayers
      expect(summary.completionPercent, equals(0.0));
    });

    test('Single source of truth property & realistic day counts', () async {
      // Setup a past date: 2026-10-14 (Wednesday)
      final pastDate = DateTime(2026, 10, 14);
      final pastDateStr = '2026-10-14';

      // 1. Salah: 4 completed fard prayers, 1 missed
      final salahEntries = <PrayerEntry>[
        PrayerEntry(
          id: '${pastDateStr}_fajr',
          date: pastDate,
          prayerType: PrayerType.fajr,
          status: PrayerStatus.completed,
          scheduledTime: pastDate,
          updatedAt: pastDate,
        ),
        PrayerEntry(
          id: '${pastDateStr}_dhuhr',
          date: pastDate,
          prayerType: PrayerType.dhuhr,
          status: PrayerStatus.completed,
          scheduledTime: pastDate,
          updatedAt: pastDate,
        ),
        PrayerEntry(
          id: '${pastDateStr}_asr',
          date: pastDate,
          prayerType: PrayerType.asr,
          status: PrayerStatus.completed,
          scheduledTime: pastDate,
          updatedAt: pastDate,
        ),
        PrayerEntry(
          id: '${pastDateStr}_maghrib',
          date: pastDate,
          prayerType: PrayerType.maghrib,
          status: PrayerStatus.completed,
          scheduledTime: pastDate,
          updatedAt: pastDate,
        ),
        PrayerEntry(
          id: '${pastDateStr}_isha',
          date: pastDate,
          prayerType: PrayerType.isha,
          status: PrayerStatus.missed,
          scheduledTime: pastDate,
          updatedAt: pastDate,
        ),
      ];

      for (final e in salahEntries) {
        salahRepo.entries[e.id] = e;
      }
      salahRepo.logs.add(DailyPrayerLog(
        date: pastDate,
        prayerEntryIds: salahEntries.map((e) => e.id).toList(),
      ));

      // 2. Quran: 1 session with 150 ayahs (10 pages) -> Below daily goal (20 pages) -> Missed
      quranRepo.sessions.add(ReadingSessionEntity(
        id: 'session_1',
        startedAt: pastDate,
        surahId: 2,
        startAyah: 1,
        endAyah: 150,
        ayahsRead: 150,
        durationSeconds: 600,
      ));

      // 3. Dhikr: 600 counts -> Above daily goal (500) -> Completed
      zikrRepo.history.add(ZikrHistoryEntity(
        id: 'zikr_1',
        zikrId: 'subhanallah',
        title: 'SubhanAllah',
        count: 600,
        targetCount: 500,
        timestamp: pastDate,
        date: pastDateStr,
      ));

      // 4. Habits: 1 daily habit completed
      final testHabit = HabitEntity(
        id: 'habit_1',
        name: 'Morning Workout',
        iconCodePoint: 1,
        colorValue: 1,
        category: 'Health',
        frequency: HabitFrequency.daily,
        createdAt: DateTime(2026, 10, 1),
        updatedAt: DateTime(2026, 10, 1),
      );
      habitRepo.habits.add(testHabit);
      habitRepo.logs.add(HabitLogEntity(
        id: 'log_1',
        habitId: 'habit_1',
        date: pastDate,
        status: HabitLogStatus.completed,
        timestamp: pastDate,
      ));

      final singleDayRange = ReportDateRange.forPeriod(ReportPeriod.daily, pastDate);
      final summary = await repository.getReportSummary(singleDayRange);
      final dailyStats = await repository.getDailyCompletionStats(singleDayRange);
      final progress = await repository.getIbadahProgress(singleDayRange);

      expect(dailyStats.length, equals(1));
      final day = dailyStats.first;

      // Completed items: 4 (Salah) + 0 (Quran missed) + 1 (Dhikr goal met) + 1 (Habit done) = 6
      expect(day.completed, equals(6));
      // Missed items: 1 (Salah missed) + 1 (Quran missed) + 0 (Dhikr) + 0 (Habit) = 2
      expect(day.missed, equals(2));
      expect(day.skipped, equals(0));
      expect(day.pending, equals(0));

      // Single source of truth property
      expect(summary.completed, equals(day.completed));
      expect(summary.missed, equals(day.missed));
      expect(summary.skipped, equals(day.skipped));
      expect(summary.pending, equals(day.pending));

      // Ibadah progress checks
      final salahProgress = progress.firstWhere((p) => p.type == IbadahType.salah);
      expect(salahProgress.completed, equals(4));
      expect(salahProgress.target, equals(5));

      final quranProgress = progress.firstWhere((p) => p.type == IbadahType.quran);
      expect(quranProgress.completed, equals(10)); // 150 / 15 = 10 pages
      expect(quranProgress.target, equals(20));

      final dhikrProgress = progress.firstWhere((p) => p.type == IbadahType.dhikr);
      expect(dhikrProgress.completed, equals(600)); // over-achievement preserved
      expect(dhikrProgress.target, equals(500));

      final habitsProgress = progress.firstWhere((p) => p.type == IbadahType.habits);
      expect(habitsProgress.completed, equals(1));
      expect(habitsProgress.target, equals(1));
    });

    test('Today items: unfinished items are pending, not missed', () async {
      // FixedNow is 2026-10-15 (Thursday)
      final todayRange = ReportDateRange.forPeriod(ReportPeriod.daily, fixedNow);

      final summary = await repository.getReportSummary(todayRange);
      final dailyStats = await repository.getDailyCompletionStats(todayRange);

      final day = dailyStats.first;
      expect(day.completed, equals(0));
      expect(day.missed, equals(0));
      // Pending: 5 Salah + 1 Quran + 1 Dhikr = 7 pending items
      expect(day.pending, equals(7));

      // Percentage excludes pending according to domain rule (completed / (total - skipped))
      // 0 / 7 = 0%
      expect(summary.completionPercent, equals(0.0));
    });

    test('Future days: present in list but all-zero counters and do not inflate targets', () async {
      final weekRange = ReportDateRange.forPeriod(ReportPeriod.weekly, fixedNow);
      final dailyStats = await repository.getDailyCompletionStats(weekRange);

      // Mon (12), Tue (13), Wed (14), Thu (15, today), Fri (16), Sat (17), Sun (18)
      expect(dailyStats.length, equals(7));

      final fri = dailyStats[4];
      final sat = dailyStats[5];
      final sun = dailyStats[6];

      expect(fri.total, equals(0));
      expect(sat.total, equals(0));
      expect(sun.total, equals(0));

      final progress = await repository.getIbadahProgress(weekRange);
      // Salah target: 4 elapsed days * 5 = 20 (not 7 * 5 = 35)
      final salahProgress = progress.firstWhere((p) => p.type == IbadahType.salah);
      expect(salahProgress.target, equals(20));
    });

    test('Menstrual-mode day: Salah skipped and excluded from target', () async {
      final pastDate = DateTime(2026, 10, 13);

      salahRepo.logs.add(DailyPrayerLog(
        date: pastDate,
        prayerEntryIds: [],
        isPeriodMode: true,
      ));

      final singleDayRange = ReportDateRange.forPeriod(ReportPeriod.daily, pastDate);
      final dailyStats = await repository.getDailyCompletionStats(singleDayRange);
      final progress = await repository.getIbadahProgress(singleDayRange);

      final day = dailyStats.first;
      expect(day.skipped, equals(5));

      final salahProgress = progress.firstWhere((p) => p.type == IbadahType.salah);
      expect(salahProgress.target, equals(0)); // 5 scheduled - 5 exempt = 0
    });

    test('Habits logic: archived excluded, mid-range creation only counted from creation, skipped handled', () async {
      final pastDate1 = DateTime(2026, 10, 12);
      final pastDate2 = DateTime(2026, 10, 13);

      final archivedHabit = HabitEntity(
        id: 'archived',
        name: 'Archived',
        iconCodePoint: 1,
        colorValue: 1,
        category: 'General',
        frequency: HabitFrequency.daily,
        isArchived: true,
        createdAt: DateTime(2026, 10, 1),
        updatedAt: DateTime(2026, 10, 1),
      );

      final midRangeHabit = HabitEntity(
        id: 'mid_habit',
        name: 'Mid Habit',
        iconCodePoint: 1,
        colorValue: 1,
        category: 'General',
        frequency: HabitFrequency.daily,
        isArchived: false,
        createdAt: pastDate2,
        updatedAt: pastDate2,
      );

      habitRepo.habits.addAll([archivedHabit, midRangeHabit]);

      // Day 1: habit was not created yet -> 0 habits scheduled
      // Day 2: habit was created and logged skipped
      habitRepo.logs.add(HabitLogEntity(
        id: 'skip_log',
        habitId: 'mid_habit',
        date: pastDate2,
        status: HabitLogStatus.skipped,
        timestamp: pastDate2,
      ));

      final twoDayRange = ReportDateRange(
        period: ReportPeriod.daily,
        start: pastDate1,
        end: pastDate2,
        anchor: pastDate2,
      );

      final dailyStats = await repository.getDailyCompletionStats(twoDayRange);
      expect(dailyStats.length, equals(2));

      // Day 2 should reflect 1 skipped habit
      final day2Stats = dailyStats[1];
      expect(day2Stats.skipped, equals(1));
    });

    test('In-memory cache behavior: caches past range, bypasses today range, invalidate clears', () async {
      final pastRange = ReportDateRange.forPeriod(
        ReportPeriod.weekly,
        DateTime(2026, 10, 5), // last week
      );

      // 1st call: hits repo
      expect(salahRepo.getLogsInRangeCalls, equals(0));
      await repository.getReportSummary(pastRange);
      expect(salahRepo.getLogsInRangeCalls, equals(1));

      // 2nd call: hits cache
      await repository.getReportSummary(pastRange);
      expect(salahRepo.getLogsInRangeCalls, equals(1));

      // Invalidate cache
      dataSource.invalidateCache();
      await repository.getReportSummary(pastRange);
      expect(salahRepo.getLogsInRangeCalls, equals(2));

      // Range containing today always bypasses cache
      final currentRange = ReportDateRange.forPeriod(ReportPeriod.weekly, fixedNow);
      await repository.getReportSummary(currentRange);
      expect(salahRepo.getLogsInRangeCalls, equals(3));
      await repository.getReportSummary(currentRange);
      expect(salahRepo.getLogsInRangeCalls, equals(4));
    });
  });
}
