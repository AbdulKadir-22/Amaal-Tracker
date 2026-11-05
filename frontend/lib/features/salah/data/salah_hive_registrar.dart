import 'package:hive_flutter/hive_flutter.dart';
import '../../../constants/storage/storage_keys.dart';
import 'models/daily_prayer_log.dart';
import 'models/nafl_log_model.dart';
import 'models/nafl_prayer_model.dart';
import 'models/nafl_user_pref_model.dart';
import 'models/prayer_component_entry.dart';
import 'models/prayer_entry.dart';
import 'models/prayer_status.dart';
import 'models/prayer_type.dart';
import 'seed/nafl_catalog_seed.dart';
import '../../../core/storage/preference_service.dart';

class SalahHiveRegistrar {
  static Future<void> registerAdaptersAndOpenBoxes({
    PreferenceService? preferenceService,
  }) async {
    if (!Hive.isAdapterRegistered(20)) {
      Hive.registerAdapter(PrayerStatusAdapter());
    }
    if (!Hive.isAdapterRegistered(21)) {
      Hive.registerAdapter(PrayerTypeAdapter());
    }
    if (!Hive.isAdapterRegistered(22)) {
      Hive.registerAdapter(PrayerComponentEntryAdapter());
    }
    if (!Hive.isAdapterRegistered(23)) {
      Hive.registerAdapter(PrayerEntryAdapter());
    }
    if (!Hive.isAdapterRegistered(24)) {
      Hive.registerAdapter(DailyPrayerLogAdapter());
    }

    // Nafl Adapters (TypeIds: 25, 26, 27)
    if (!Hive.isAdapterRegistered(25)) {
      Hive.registerAdapter(NaflPrayerModelAdapter());
    }
    if (!Hive.isAdapterRegistered(26)) {
      Hive.registerAdapter(NaflLogModelAdapter());
    }
    if (!Hive.isAdapterRegistered(27)) {
      Hive.registerAdapter(NaflUserPrefModelAdapter());
    }

    await Hive.openBox<PrayerEntry>(StorageKeys.salahPrayerEntriesBox);
    await Hive.openBox<DailyPrayerLog>(StorageKeys.salahDailyLogsBox);

    // Open Nafl Boxes
    await Hive.openBox<NaflPrayerModel>(StorageKeys.naflCatalogBox);
    await Hive.openBox<NaflLogModel>(StorageKeys.naflLogsBox);
    await Hive.openBox<NaflUserPrefModel>(StorageKeys.naflUserPrefBox);

    await seedNaflCatalogIfNeeded(preferenceService: preferenceService);
  }

  /// Versioned, idempotent catalog seeding.
  /// On version bump, updates/upserts catalog entries by id without touching logs or user prefs.
  static Future<void> seedNaflCatalogIfNeeded({
    PreferenceService? preferenceService,
    Box<NaflPrayerModel>? catalogBoxOverride,
  }) async {
    final box = catalogBoxOverride ??
        Hive.box<NaflPrayerModel>(StorageKeys.naflCatalogBox);
    final storedVersion = preferenceService?.getNaflCatalogVersion() ?? 0;

    if (box.isEmpty || storedVersion < kNaflCatalogVersion) {
      for (final prayer in kNaflCatalogSeed) {
        await box.put(prayer.id, prayer);
      }
      await preferenceService?.setNaflCatalogVersion(kNaflCatalogVersion);
    }
  }
}
