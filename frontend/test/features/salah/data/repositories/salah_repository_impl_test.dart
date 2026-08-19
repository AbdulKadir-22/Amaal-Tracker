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

  @override
  MenstrualCycleModel? getMenstrualCycle() => cycleOverride;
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
  });
}
