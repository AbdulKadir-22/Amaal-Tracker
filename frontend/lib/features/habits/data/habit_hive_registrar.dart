import 'package:hive_flutter/hive_flutter.dart';
import '../../../constants/storage/storage_keys.dart';
import 'models/habit_log_model.dart';
import 'models/habit_model.dart';

class HabitHiveRegistrar {
  static Future<void> registerAdaptersAndOpenBoxes() async {
    if (!Hive.isAdapterRegistered(50)) {
      Hive.registerAdapter(HabitModelAdapter());
    }
    if (!Hive.isAdapterRegistered(51)) {
      Hive.registerAdapter(HabitLogModelAdapter());
    }

    if (!Hive.isBoxOpen(StorageKeys.habitsBox)) {
      await Hive.openBox<HabitModel>(StorageKeys.habitsBox);
    }
    if (!Hive.isBoxOpen(StorageKeys.habitLogsBox)) {
      await Hive.openBox<HabitLogModel>(StorageKeys.habitLogsBox);
    }
  }
}
