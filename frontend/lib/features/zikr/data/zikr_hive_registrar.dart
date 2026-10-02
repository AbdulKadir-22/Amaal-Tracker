import 'package:hive_flutter/hive_flutter.dart';
import '../../../constants/storage/storage_keys.dart';
import 'models/zikr_history_model.dart';
import 'models/zikr_model.dart';
import 'models/zikr_reminder_model.dart';

class ZikrHiveRegistrar {
  static Future<void> registerAdaptersAndOpenBoxes() async {
    if (!Hive.isAdapterRegistered(30)) {
      Hive.registerAdapter(ZikrModelAdapter());
    }
    if (!Hive.isAdapterRegistered(31)) {
      Hive.registerAdapter(ZikrHistoryModelAdapter());
    }
    if (!Hive.isAdapterRegistered(32)) {
      Hive.registerAdapter(ZikrReminderModelAdapter());
    }

    await Hive.openBox<ZikrModel>(StorageKeys.zikrBox);
    await Hive.openBox<ZikrHistoryModel>(StorageKeys.zikrHistoryBox);
    await Hive.openBox<ZikrReminderModel>(StorageKeys.zikrReminderBox);
  }
}
