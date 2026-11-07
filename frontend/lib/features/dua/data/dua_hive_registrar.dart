import 'package:hive_flutter/hive_flutter.dart';
import '../../../constants/storage/storage_keys.dart';
import 'models/custom_dua_hive_model.dart';
import 'models/dua_recitation_hive_model.dart';

class DuaHiveRegistrar {
  static Future<void> registerAdaptersAndOpenBoxes() async {
    if (!Hive.isAdapterRegistered(80)) {
      Hive.registerAdapter(CustomDuaHiveModelAdapter());
    }
    if (!Hive.isAdapterRegistered(81)) {
      Hive.registerAdapter(DuaRecitationHiveModelAdapter());
    }

    if (!Hive.isBoxOpen(StorageKeys.duaCustomBox)) {
      await Hive.openBox<CustomDuaHiveModel>(StorageKeys.duaCustomBox);
    }
    if (!Hive.isBoxOpen(StorageKeys.duaBookmarksBox)) {
      await Hive.openBox<String>(StorageKeys.duaBookmarksBox);
    }
    if (!Hive.isBoxOpen(StorageKeys.duaFavoritesBox)) {
      await Hive.openBox<String>(StorageKeys.duaFavoritesBox);
    }
    if (!Hive.isBoxOpen(StorageKeys.duaRecitationsBox)) {
      await Hive.openBox<DuaRecitationHiveModel>(StorageKeys.duaRecitationsBox);
    }
  }
}
