import 'package:amaal_tracker/features/salah/data/models/daily_prayer_log.dart';
import 'package:amaal_tracker/features/salah/data/models/prayer_entry.dart';
import 'package:amaal_tracker/features/salah/data/models/prayer_status.dart';
import 'package:amaal_tracker/features/salah/data/models/prayer_type.dart';
import 'package:amaal_tracker/features/salah/domain/models/streak_result.dart';
import 'package:amaal_tracker/features/salah/domain/usecases/calculate_streak_usecase.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late CalculateStreakUseCase useCase;

  setUp(() {
    useCase = const CalculateStreakUseCase();
  });

  DateTime date(int year, int month, int day) => DateTime(year, month, day);

  DailyPrayerLog createLog(DateTime dt, List<String> ids, {bool isPeriod = false}) {
    return DailyPrayerLog(
      date: dt,
      prayerEntryIds: ids,
      isPeriodMode: isPeriod,
    );
  }

  PrayerEntry createEntry({
    required String id,
    required DateTime dt,
    required PrayerType type,
    required PrayerStatus status,
  }) {
    return PrayerEntry(
      id: id,
      date: dt,
      prayerType: type,
      status: status,
      scheduledTime: dt,
      updatedAt: dt,
    );
  }

  Map<String, PrayerEntry> createFullDayEntries(
    DateTime dt,
    PrayerStatus status,
  ) {
    final map = <String, PrayerEntry>{};
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    final dateStr = '$y-$m-$d';

    for (final type in PrayerType.values) {
      final id = '${dateStr}_${type.name}';
      map[id] = createEntry(id: id, dt: dt, type: type, status: status);
    }
    return map;
  }

  List<String> getFullDayIds(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    final dateStr = '$y-$m-$d';
    return PrayerType.values.map((t) => '${dateStr}_${t.name}').toList();
  }

  group('CalculateStreakUseCase', () {
    test('returns (0,0) when logs list is empty', () {
      final result = useCase([], {}, today: date(2026, 8, 14));
      expect(result, const StreakResult(currentStreak: 0, longestStreak: 0));
    });

    test('counts contiguous completed days including qadha', () {
      final today = date(2026, 8, 14);
      final day1 = date(2026, 8, 12);
      final day2 = date(2026, 8, 13);
      final day3 = date(2026, 8, 14);

      final entries = <String, PrayerEntry>{
        ...createFullDayEntries(day1, PrayerStatus.completed),
        ...createFullDayEntries(day2, PrayerStatus.qadha),
        ...createFullDayEntries(day3, PrayerStatus.completed),
      };

      final logs = [
        createLog(day1, getFullDayIds(day1)),
        createLog(day2, getFullDayIds(day2)),
        createLog(day3, getFullDayIds(day3)),
      ];

      final result = useCase(logs, entries, today: today);
      expect(result.currentStreak, equals(3));
      expect(result.longestStreak, equals(3));
    });

    test('breaks streak when a day has a missed prayer', () {
      final today = date(2026, 8, 14);
      final day1 = date(2026, 8, 12);
      final day2 = date(2026, 8, 13);
      final day3 = date(2026, 8, 14);

      final entries = <String, PrayerEntry>{
        ...createFullDayEntries(day1, PrayerStatus.completed),
        ...createFullDayEntries(day2, PrayerStatus.completed),
        ...createFullDayEntries(day3, PrayerStatus.completed),
      };

      // Mark Fajr on day2 as missed
      final day2FajrId = '${date(2026, 8, 13).year.toString().padLeft(4, '0')}-08-13_fajr';
      entries[day2FajrId] = createEntry(
        id: day2FajrId,
        dt: day2,
        type: PrayerType.fajr,
        status: PrayerStatus.missed,
      );

      final logs = [
        createLog(day1, getFullDayIds(day1)),
        createLog(day2, getFullDayIds(day2)),
        createLog(day3, getFullDayIds(day3)),
      ];

      final result = useCase(logs, entries, today: today);
      // Today is completed (+1), day2 has missed prayer -> break. So current streak is 1.
      expect(result.currentStreak, equals(1));
      expect(result.longestStreak, equals(1));
    });

    test('transparently skips period mode (exempted) days without breaking streak', () {
      final today = date(2026, 8, 15);
      final day1 = date(2026, 8, 11);
      final day2 = date(2026, 8, 12); // Period day
      final day3 = date(2026, 8, 13); // Period day
      final day4 = date(2026, 8, 14);
      final day5 = date(2026, 8, 15);

      final entries = <String, PrayerEntry>{
        ...createFullDayEntries(day1, PrayerStatus.completed),
        ...createFullDayEntries(day2, PrayerStatus.exempted),
        ...createFullDayEntries(day3, PrayerStatus.exempted),
        ...createFullDayEntries(day4, PrayerStatus.completed),
        ...createFullDayEntries(day5, PrayerStatus.completed),
      };

      final logs = [
        createLog(day1, getFullDayIds(day1)),
        createLog(day2, getFullDayIds(day2), isPeriod: true),
        createLog(day3, getFullDayIds(day3), isPeriod: true),
        createLog(day4, getFullDayIds(day4)),
        createLog(day5, getFullDayIds(day5)),
      ];

      final result = useCase(logs, entries, today: today);
      // Completed days: day1, day4, day5 = 3 days total visible streak
      expect(result.currentStreak, equals(3));
      expect(result.longestStreak, equals(3));
    });

    test('retroactive restore: marking missed prayer as qadha restores streak', () {
      final today = date(2026, 8, 14);
      final day1 = date(2026, 8, 12);
      final day2 = date(2026, 8, 13);
      final day3 = date(2026, 8, 14);

      final entries = <String, PrayerEntry>{
        ...createFullDayEntries(day1, PrayerStatus.completed),
        ...createFullDayEntries(day2, PrayerStatus.completed),
        ...createFullDayEntries(day3, PrayerStatus.completed),
      };

      final day2FajrId = '2026-08-13_fajr';
      entries[day2FajrId] = createEntry(
        id: day2FajrId,
        dt: day2,
        type: PrayerType.fajr,
        status: PrayerStatus.missed,
      );

      final logs = [
        createLog(day1, getFullDayIds(day1)),
        createLog(day2, getFullDayIds(day2)),
        createLog(day3, getFullDayIds(day3)),
      ];

      // Before fix: streak is 1
      var result = useCase(logs, entries, today: today);
      expect(result.currentStreak, equals(1));

      // Retroactive update: user marks missed -> qadha
      entries[day2FajrId] = createEntry(
        id: day2FajrId,
        dt: day2,
        type: PrayerType.fajr,
        status: PrayerStatus.qadha,
      );

      // Recalculate streak
      result = useCase(logs, entries, today: today);
      expect(result.currentStreak, equals(3));
      expect(result.longestStreak, equals(3));
    });
  });
}
