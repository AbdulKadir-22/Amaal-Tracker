import 'package:hive_flutter/hive_flutter.dart';
import 'models/journal_model.dart';

class JournalHiveRegistrar {
  static Future<void> registerAndOpenBox() async {
    if (!Hive.isAdapterRegistered(40)) {
      Hive.registerAdapter(JournalModelAdapter());
    }
    await Hive.openBox<JournalModel>('journal_box');
  }
}
