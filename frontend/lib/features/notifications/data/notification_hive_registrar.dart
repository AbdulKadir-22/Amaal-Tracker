import 'package:hive_flutter/hive_flutter.dart';
import '../../../constants/storage/storage_keys.dart';
import 'models/notification_model.dart';

class NotificationHiveRegistrar {
  static Future<void> registerAdaptersAndOpenBoxes() async {
    if (!Hive.isAdapterRegistered(70)) {
      Hive.registerAdapter(NotificationModelAdapter());
    }

    await Hive.openBox<NotificationModel>(StorageKeys.notificationsBox);
  }
}
