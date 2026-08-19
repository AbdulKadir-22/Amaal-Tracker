import 'package:hive_flutter/hive_flutter.dart';
import '../../../constants/storage/storage_keys.dart';
import 'models/daily_prayer_log.dart';
import 'models/prayer_component_entry.dart';
import 'models/prayer_entry.dart';
import 'models/prayer_status.dart';
import 'models/prayer_type.dart';

class SalahHiveRegistrar {
  static Future<void> registerAdaptersAndOpenBoxes() async {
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

    await Hive.openBox<PrayerEntry>(StorageKeys.salahPrayerEntriesBox);
    await Hive.openBox<DailyPrayerLog>(StorageKeys.salahDailyLogsBox);
  }
}
