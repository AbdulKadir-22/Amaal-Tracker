import 'package:hive_flutter/hive_flutter.dart';
import '../../../constants/storage/storage_keys.dart';
import 'models/bookmark_model.dart';
import 'models/reading_progress_model.dart';
import 'models/reading_session_model.dart';

class QuranHiveRegistrar {
  static Future<void> registerAdaptersAndOpenBoxes() async {
    if (!Hive.isAdapterRegistered(60)) {
      Hive.registerAdapter(BookmarkModelAdapter());
    }
    if (!Hive.isAdapterRegistered(61)) {
      Hive.registerAdapter(ReadingProgressModelAdapter());
    }
    if (!Hive.isAdapterRegistered(62)) {
      Hive.registerAdapter(ReadingSessionModelAdapter());
    }

    if (!Hive.isBoxOpen(StorageKeys.quranBookmarksBox)) {
      await Hive.openBox<BookmarkModel>(StorageKeys.quranBookmarksBox);
    }
    if (!Hive.isBoxOpen(StorageKeys.quranProgressBox)) {
      await Hive.openBox<ReadingProgressModel>(StorageKeys.quranProgressBox);
    }
    if (!Hive.isBoxOpen(StorageKeys.quranSessionsBox)) {
      await Hive.openBox<ReadingSessionModel>(StorageKeys.quranSessionsBox);
    }
  }
}
