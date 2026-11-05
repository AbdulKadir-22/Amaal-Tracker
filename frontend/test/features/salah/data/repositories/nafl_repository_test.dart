import 'dart:io';
import 'package:amaal_tracker/core/storage/hive_storage_service.dart';
import 'package:amaal_tracker/core/storage/preference_service.dart';
import 'package:amaal_tracker/features/salah/data/models/nafl_log_model.dart';
import 'package:amaal_tracker/features/salah/data/models/nafl_prayer_model.dart';
import 'package:amaal_tracker/features/salah/data/models/nafl_user_pref_model.dart';
import 'package:amaal_tracker/features/salah/data/repositories/salah_repository_impl.dart';
import 'package:amaal_tracker/features/salah/data/salah_hive_registrar.dart';
import 'package:amaal_tracker/features/salah/data/seed/nafl_catalog_seed.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MockHiveStorageService extends HiveStorageService {}

void main() {
  late Directory tempDir;
  late Box<NaflPrayerModel> catalogBox;
  late Box<NaflLogModel> logsBox;
  late Box<NaflUserPrefModel> userPrefBox;
  late MockHiveStorageService storageService;
  late SalahRepositoryImpl repository;
  late PreferenceService preferenceService;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('nafl_repo_test');
    Hive.init(tempDir.path);
    if (!Hive.isAdapterRegistered(25)) {
      Hive.registerAdapter(NaflPrayerModelAdapter());
    }
    if (!Hive.isAdapterRegistered(26)) {
      Hive.registerAdapter(NaflLogModelAdapter());
    }
    if (!Hive.isAdapterRegistered(27)) {
      Hive.registerAdapter(NaflUserPrefModelAdapter());
    }
  });

  tearDownAll(() async {
    await Hive.deleteFromDisk();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  setUp(() async {
    final timestamp = DateTime.now().microsecondsSinceEpoch;
    catalogBox = await Hive.openBox<NaflPrayerModel>('nafl_catalog_box_$timestamp');
    logsBox = await Hive.openBox<NaflLogModel>('nafl_logs_box_$timestamp');
    userPrefBox = await Hive.openBox<NaflUserPrefModel>('nafl_user_pref_box_$timestamp');

    SharedPreferences.setMockInitialValues({});
    final sharedPrefs = await SharedPreferences.getInstance();
    preferenceService = PreferenceService(sharedPrefs);

    storageService = MockHiveStorageService();
    repository = SalahRepositoryImpl(
      storageService: storageService,
      naflCatalogBox: catalogBox,
      naflLogsBox: logsBox,
      naflUserPrefBox: userPrefBox,
    );
  });

  tearDown(() async {
    await catalogBox.clear();
    await logsBox.clear();
    await userPrefBox.clear();
    await catalogBox.close();
    await logsBox.close();
    await userPrefBox.close();
  });

  group('Nafl Repository & Seeding Tests', () {
    test('Seeding is idempotent and seeds exactly 11 prayers', () async {
      await SalahHiveRegistrar.seedNaflCatalogIfNeeded(
        preferenceService: preferenceService,
        catalogBoxOverride: catalogBox,
      );

      expect(catalogBox.length, equals(11));
      expect(preferenceService.getNaflCatalogVersion(), equals(kNaflCatalogVersion));

      // Calling seed again does not duplicate items
      await SalahHiveRegistrar.seedNaflCatalogIfNeeded(
        preferenceService: preferenceService,
        catalogBoxOverride: catalogBox,
      );
      expect(catalogBox.length, equals(11));

      final catalog = await repository.getNaflCatalog();
      expect(catalog.length, equals(11));
      expect(catalog.first.id, equals('tahajjud'));
      expect(catalog.first.sortOrder, equals(1));
      expect(catalog.last.id, equals('khusuf'));
      expect(catalog.last.sortOrder, equals(11));
    });

    test('Version bump updates catalog content without touching logs or preferences', () async {
      await SalahHiveRegistrar.seedNaflCatalogIfNeeded(
        preferenceService: preferenceService,
        catalogBoxOverride: catalogBox,
      );

      // Log Tahajjud and toggle favorite
      await repository.logNaflPrayer(
        prayerId: 'tahajjud',
        dateKey: '2026-10-29',
        rakat: 4,
        note: 'Night worship',
      );
      await repository.toggleNaflFavorite('tahajjud');
      await repository.setNaflWeeklyGoal('tahajjud', 3);

      // Verify log and pref exist
      final initialLog = await repository.getNaflLog('tahajjud', '2026-10-29');
      expect(initialLog, isNotNull);
      expect(initialLog!.rakat, equals(4));

      final initialPref = await repository.getNaflUserPref('tahajjud');
      expect(initialPref.isFavorite, isTrue);
      expect(initialPref.weeklyGoal, equals(3));

      // Simulate a previous version stored, then re-seed
      await preferenceService.setNaflCatalogVersion(0);
      await SalahHiveRegistrar.seedNaflCatalogIfNeeded(
        preferenceService: preferenceService,
        catalogBoxOverride: catalogBox,
      );

      // Preferences and logs must remain intact
      final postLog = await repository.getNaflLog('tahajjud', '2026-10-29');
      expect(postLog, isNotNull);
      expect(postLog!.rakat, equals(4));
      expect(postLog.note, equals('Night worship'));

      final postPref = await repository.getNaflUserPref('tahajjud');
      expect(postPref.isFavorite, isTrue);
      expect(postPref.weeklyGoal, equals(3));
    });

    test('Log upsert updates rakat and note on same day instead of duplicating', () async {
      const dateKey = '2026-10-29';
      await repository.logNaflPrayer(
        prayerId: 'duha',
        dateKey: dateKey,
        rakat: 2,
        note: 'First log',
      );

      var logsMap = await repository.getTodayNaflLogs(dateKey);
      expect(logsMap.containsKey('duha'), isTrue);
      expect(logsMap['duha']!.rakat, equals(2));
      expect(logsMap['duha']!.note, equals('First log'));
      expect(logsBox.length, equals(1));

      // Update same prayer on same date
      await repository.logNaflPrayer(
        prayerId: 'duha',
        dateKey: dateKey,
        rakat: 4,
        note: 'Updated to 4 rakats',
      );

      logsMap = await repository.getTodayNaflLogs(dateKey);
      expect(logsBox.length, equals(1)); // Still only 1 record
      expect(logsMap['duha']!.rakat, equals(4));
      expect(logsMap['duha']!.note, equals('Updated to 4 rakats'));
    });

    test('Remove log deletes log for specific prayer and date', () async {
      const dateKey = '2026-10-29';
      await repository.logNaflPrayer(
        prayerId: 'tahajjud',
        dateKey: dateKey,
        rakat: 8,
      );

      expect(await repository.getNaflLog('tahajjud', dateKey), isNotNull);

      await repository.removeNaflLog('tahajjud', dateKey);

      expect(await repository.getNaflLog('tahajjud', dateKey), isNull);
      final logsMap = await repository.getTodayNaflLogs(dateKey);
      expect(logsMap.containsKey('tahajjud'), isFalse);
    });

    test('Weekly progress calculates across week boundaries (Mon-Sun)', () async {
      // 2026-10-29 is Thursday.
      // Monday is 2026-10-26, Sunday is 2026-11-01
      final thursday = DateTime(2026, 10, 29);

      // Log Monday (2026-10-26), Thursday (2026-10-29), and Saturday (2026-10-31)
      await repository.logNaflPrayer(
        prayerId: 'tahajjud',
        dateKey: '2026-10-26',
        rakat: 4,
      );
      await repository.logNaflPrayer(
        prayerId: 'tahajjud',
        dateKey: '2026-10-29',
        rakat: 4,
      );
      await repository.logNaflPrayer(
        prayerId: 'tahajjud',
        dateKey: '2026-10-31',
        rakat: 4,
      );

      // Also log next Monday (2026-11-02), which belongs to next week
      await repository.logNaflPrayer(
        prayerId: 'tahajjud',
        dateKey: '2026-11-02',
        rakat: 4,
      );

      final progress = await repository.getNaflWeeklyProgress('tahajjud', thursday);
      expect(progress.length, equals(7));
      expect(progress[0], isTrue);  // Mon (26)
      expect(progress[1], isFalse); // Tue (27)
      expect(progress[2], isFalse); // Wed (28)
      expect(progress[3], isTrue);  // Thu (29)
      expect(progress[4], isFalse); // Fri (30)
      expect(progress[5], isTrue);  // Sat (31)
      expect(progress[6], isFalse); // Sun (01)

      // Next week's progress check (Nov 2)
      final nextWeekProgress = await repository.getNaflWeeklyProgress(
        'tahajjud',
        DateTime(2026, 11, 2),
      );
      expect(nextWeekProgress[0], isTrue); // Mon (Nov 2)
      expect(nextWeekProgress[3], isFalse); // Thu of next week
    });
  });
}
