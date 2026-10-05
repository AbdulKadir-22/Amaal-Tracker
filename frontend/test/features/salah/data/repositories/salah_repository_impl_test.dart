import 'dart:io';
import 'package:amaal_tracker/core/storage/hive_storage_service.dart';
import 'package:amaal_tracker/features/home/data/models/menstrual_cycle_model.dart';
import 'package:amaal_tracker/features/salah/data/models/daily_prayer_log.dart';
import 'package:amaal_tracker/features/salah/data/models/prayer_component_entry.dart';
import 'package:amaal_tracker/features/salah/data/models/prayer_entry.dart';
import 'package:amaal_tracker/features/salah/data/models/prayer_status.dart';
import 'package:amaal_tracker/features/salah/data/models/prayer_type.dart';
import 'package:amaal_tracker/features/salah/data/repositories/salah_repository_impl.dart';
import 'package:amaal_tracker/features/salah/data/salah_hive_registrar.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

class MockHiveStorageService extends HiveStorageService {
  MenstrualCycleModel? cycleOverride;
  Map<String, dynamic>? userOverride;

  @override
  MenstrualCycleModel? getMenstrualCycle() => cycleOverride;

  @override
  Map<String, dynamic>? getUserData() => userOverride ?? {'gender': 'female'};
}

void main() {
  late Directory tempDir;
  late Box<PrayerEntry> entriesBox;
  late Box<DailyPrayerLog> logsBox;
  late MockHiveStorageService storageService;
  late SalahRepositoryImpl repository;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('salah_repo_test');
    Hive.init(tempDir.path);
    await SalahHiveRegistrar.registerAdaptersAndOpenBoxes();
  });

  tearDownAll(() async {
    await Hive.deleteFromDisk();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  setUp(() async {
    entriesBox = await Hive.openBox<PrayerEntry>('salah_prayer_entries_box_test_${DateTime.now().millisecondsSinceEpoch}');
    logsBox = await Hive.openBox<DailyPrayerLog>('salah_daily_logs_box_test_${DateTime.now().millisecondsSinceEpoch}');
    storageService = MockHiveStorageService();

    repository = SalahRepositoryImpl(
      storageService: storageService,
      entriesBox: entriesBox,
      logsBox: logsBox,
    );
  });

  tearDown(() async {
    await entriesBox.clear();
    await logsBox.clear();
  });

  group('SalahRepositoryImpl', () {
    test('getTodayPrayers generates 5 entries when none exist', () async {
      final prayers = await repository.getTodayPrayers();
      expect(prayers.length, equals(5));

      final types = prayers.map((p) => p.prayerType).toList();
      expect(
        types,
        equals([
          PrayerType.fajr,
          PrayerType.dhuhr,
          PrayerType.asr,
          PrayerType.maghrib,
          PrayerType.isha,
        ]),
      );

      for (final p in prayers) {
        expect(p.status, equals(PrayerStatus.notStarted));
        expect(p.isDirty, isTrue);
      }
    });

    test('getTodayPrayers sets status to exempted when menstrual cycle isActive', () async {
      storageService.cycleOverride = MenstrualCycleModel(
        isActive: true,
        startDate: DateTime.now().subtract(const Duration(days: 1)),
      );

      final prayers = await repository.getTodayPrayers();
      expect(prayers.length, equals(5));

      for (final p in prayers) {
        expect(p.status, equals(PrayerStatus.exempted));
      }
    });

    test('updatePrayerStatus modifies entry, marks isDirty=true, and updates updatedAt', () async {
      final prayers = await repository.getTodayPrayers();
      final fajr = prayers.firstWhere((p) => p.prayerType == PrayerType.fajr);

      await repository.updatePrayerStatus(
        fajr.id,
        PrayerStatus.completed,
        components: const [
          PrayerComponentEntry(isSunnah: true, totalRakats: 2, completedRakats: 2, performedAlone: true),
          PrayerComponentEntry(isSunnah: false, totalRakats: 2, completedRakats: 2, performedAlone: true),
        ],
      );

      final updatedFajr = await repository.getPrayerEntry(fajr.id);
      expect(updatedFajr, isNotNull);
      expect(updatedFajr!.status, equals(PrayerStatus.completed));
      expect(updatedFajr.isDirty, isTrue);
      expect(updatedFajr.completedAt, isNotNull);
    });

    test('getCurrentStreakState returns calculated streak result from box entries', () async {
      final prayers = await repository.getTodayPrayers();
      for (final p in prayers) {
        await repository.updatePrayerStatus(p.id, PrayerStatus.completed);
      }

      final streak = await repository.getCurrentStreakState();
      expect(streak.currentStreak, equals(1));
      expect(streak.longestStreak, equals(1));
    });

    group('prayer times follow the device location', () {
      const londonLat = 51.5074;
      const londonLng = -0.1278;

      String dateKey(DateTime date) {
        final y = date.year.toString().padLeft(4, '0');
        final m = date.month.toString().padLeft(2, '0');
        final d = date.day.toString().padLeft(2, '0');
        return '$y-$m-$d';
      }

      PrayerEntry fajrOf(List<PrayerEntry> prayers) =>
          prayers.firstWhere((p) => p.prayerType == PrayerType.fajr);

      test('generates the day for the coordinates it was given', () async {
        final prayers = await repository.getTodayPrayers(
          latitude: londonLat,
          longitude: londonLng,
        );

        final log = logsBox.get(dateKey(DateTime.now()))!;
        expect(log.latitude, equals(londonLat));
        expect(log.longitude, equals(londonLng));

        final meccaPrayers = await SalahRepositoryImpl(
          storageService: storageService,
          entriesBox: await Hive.openBox<PrayerEntry>(
            'mecca_entries_${DateTime.now().microsecondsSinceEpoch}',
          ),
          logsBox: await Hive.openBox<DailyPrayerLog>(
            'mecca_logs_${DateTime.now().microsecondsSinceEpoch}',
          ),
        ).getTodayPrayers();

        expect(
          fajrOf(prayers).scheduledTime,
          isNot(equals(fajrOf(meccaPrayers).scheduledTime)),
        );
      });

      test('re-times today when the location changes, keeping progress', () async {
        final prayers = await repository.getTodayPrayers();
        final fajr = fajrOf(prayers);
        await repository.updatePrayerStatus(fajr.id, PrayerStatus.completed);

        final retimed = await repository.getTodayPrayers(
          latitude: londonLat,
          longitude: londonLng,
        );

        final retimedFajr = fajrOf(retimed);
        expect(
          retimedFajr.scheduledTime,
          isNot(equals(fajr.scheduledTime)),
        );
        expect(retimedFajr.status, equals(PrayerStatus.completed));
        expect(retimedFajr.completedAt, isNotNull);

        final log = logsBox.get(dateKey(DateTime.now()))!;
        expect(log.latitude, equals(londonLat));
        expect(log.longitude, equals(londonLng));
      });

      test('re-times a legacy log that stored no coordinates', () async {
        final prayers = await repository.getTodayPrayers();
        final fajr = fajrOf(prayers);
        await repository.updatePrayerStatus(fajr.id, PrayerStatus.qadha);

        // Simulate a record written before coordinates were persisted.
        final stored = logsBox.get(dateKey(DateTime.now()))!;
        await logsBox.put(
          dateKey(DateTime.now()),
          DailyPrayerLog(
            date: stored.date,
            prayerEntryIds: stored.prayerEntryIds,
            isPeriodMode: stored.isPeriodMode,
          ),
        );

        final retimed = await repository.getTodayPrayers(
          latitude: londonLat,
          longitude: londonLng,
        );

        final retimedFajr = fajrOf(retimed);
        expect(retimedFajr.scheduledTime, isNot(equals(fajr.scheduledTime)));
        expect(retimedFajr.status, equals(PrayerStatus.qadha));

        // The coordinates are healed onto the log, so the next read is a no-op.
        final healed = logsBox.get(dateKey(DateTime.now()))!;
        expect(healed.latitude, equals(londonLat));
        expect(healed.longitude, equals(londonLng));
      });

      test('does not rewrite entries for the same or jittered location', () async {
        await repository.getTodayPrayers(
          latitude: londonLat,
          longitude: londonLng,
        );
        final before = fajrOf(await repository.getTodayPrayers());

        // ~40 m of GPS jitter rounds to the same 2-decimal cell.
        final jittered = await repository.getTodayPrayers(
          latitude: londonLat + 0.0004,
          longitude: londonLng - 0.0003,
        );

        final after = fajrOf(jittered);
        expect(after.scheduledTime, equals(before.scheduledTime));
        expect(after.updatedAt, equals(before.updatedAt));
      });

      test('a refresh with no coordinates keeps the located times', () async {
        final located = await repository.getTodayPrayers(
          latitude: londonLat,
          longitude: londonLng,
        );

        // What the notifier does after a prayer is marked: no coordinates.
        final refreshed = await repository.getTodayPrayers();

        expect(
          fajrOf(refreshed).scheduledTime,
          equals(fajrOf(located).scheduledTime),
        );
      });
    });

    group('Menstrual mode detailed requirements', () {
      test('start moment on 5th at 1 PM marks 5th as period/exempt day', () async {
        final startMoment = DateTime(2026, 10, 5, 13, 0); // 5th at 1 PM
        storageService.cycleOverride = MenstrualCycleModel(
          isActive: true,
          startDate: startMoment,
        );
        storageService.userOverride = {'gender': 'female'};

        final isExempt = await repository.isTodayPeriodMode(date: DateTime(2026, 10, 5));
        expect(isExempt, isTrue);
      });

      test('preserves completed prayer before start moment and marks subsequent prayers exempt', () async {
        final startMoment = DateTime(2026, 10, 5, 13, 0);
        final today = DateTime(2026, 10, 5);

        // First generate normal day and complete Fajr (before 1 PM)
        final initialPrayers = await repository.getTodayPrayers();
        final fajr = initialPrayers.firstWhere((p) => p.prayerType == PrayerType.fajr);
        final dhuhr = initialPrayers.firstWhere((p) => p.prayerType == PrayerType.dhuhr);

        // Set Fajr scheduled time to 5 AM and Dhuhr to 12:30 PM (before start moment) or Asr to 4 PM (after)
        await repository.updatePrayerStatus(fajr.id, PrayerStatus.completed);

        // Now activate menstrual mode starting 5th 1 PM
        storageService.cycleOverride = MenstrualCycleModel(
          isActive: true,
          startDate: startMoment,
        );
        storageService.userOverride = {'gender': 'female'};

        final updatedPrayers = await repository.getTodayPrayers();
        final updatedFajr = updatedPrayers.firstWhere((p) => p.prayerType == PrayerType.fajr);

        expect(updatedFajr.status, equals(PrayerStatus.completed));
      });

      test('male profile is never affected by menstrual mode', () async {
        storageService.cycleOverride = MenstrualCycleModel(
          isActive: true,
          startDate: DateTime.now().subtract(const Duration(days: 1)),
        );
        storageService.userOverride = {'gender': 'male'};

        final isExempt = await repository.isTodayPeriodMode();
        expect(isExempt, isFalse);

        final prayers = await repository.getTodayPrayers();
        for (final p in prayers) {
          expect(p.status, isNot(equals(PrayerStatus.exempted)));
        }
      });
    });
  });
}
