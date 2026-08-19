import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../constants/storage/storage_keys.dart';
import '../../features/home/data/models/daily_progress_model.dart';
import '../../features/home/data/models/menstrual_cycle_model.dart';
import '../sync/pending_sync_item.dart';

import '../../features/salah/data/salah_hive_registrar.dart';

class HiveStorageService {
  static const String userBoxName = 'user_box';
  static const String syncQueueBoxName = 'sync_queue_box';
  static const String currentUserKey = 'current_user';
  static const String currentMenstrualCycleKey = 'current_menstrual_cycle';

  static Future<void> init() async {
    await Hive.initFlutter();

    if (!Hive.isAdapterRegistered(10)) {
      Hive.registerAdapter(DailyProgressModelAdapter());
    }
    if (!Hive.isAdapterRegistered(12)) {
      Hive.registerAdapter(MenstrualCycleEntryAdapter());
    }
    if (!Hive.isAdapterRegistered(11)) {
      Hive.registerAdapter(MenstrualCycleModelAdapter());
    }

    await Hive.openBox(userBoxName);
    await Hive.openBox(syncQueueBoxName);
    await Hive.openBox<DailyProgressModel>(StorageKeys.dailyProgressBox);
    await Hive.openBox<MenstrualCycleModel>(StorageKeys.menstrualCycleBox);

    await SalahHiveRegistrar.registerAdaptersAndOpenBoxes();
  }


  // --- User Profile Local Cache ---
  Future<void> saveUserData(Map<String, dynamic> userJson) async {
    final box = Hive.box(userBoxName);
    await box.put(currentUserKey, jsonEncode(userJson));
  }

  Map<String, dynamic>? getUserData() {
    final box = Hive.box(userBoxName);
    final rawData = box.get(currentUserKey);
    if (rawData == null) return null;
    try {
      if (rawData is String) {
        return jsonDecode(rawData) as Map<String, dynamic>;
      } else if (rawData is Map) {
        return Map<String, dynamic>.from(rawData);
      }
    } catch (e) {
      debugPrint('Error reading user data from Hive: $e');
    }
    return null;
  }

  Future<void> deleteUserData() async {
    final box = Hive.box(userBoxName);
    await box.delete(currentUserKey);
  }

  // --- Pending Synchronization Queue Storage ---
  Future<void> savePendingSyncItem(PendingSyncItem item) async {
    final box = Hive.box(syncQueueBoxName);
    await box.put(item.id, jsonEncode(item.toJson()));
  }

  List<PendingSyncItem> getPendingSyncQueue() {
    final box = Hive.box(syncQueueBoxName);
    final items = <PendingSyncItem>[];

    for (final key in box.keys) {
      final rawData = box.get(key);
      if (rawData != null) {
        try {
          if (rawData is String) {
            final jsonMap = jsonDecode(rawData) as Map<String, dynamic>;
            items.add(PendingSyncItem.fromJson(jsonMap));
          } else if (rawData is Map) {
            items.add(PendingSyncItem.fromJson(Map<String, dynamic>.from(rawData)));
          }
        } catch (e) {
          debugPrint('Error decoding sync queue item from Hive ($key): $e');
        }
      }
    }

    // Sort chronologically (oldest actions first)
    items.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return items;
  }

  Future<void> removePendingSyncItem(String id) async {
    final box = Hive.box(syncQueueBoxName);
    await box.delete(id);
  }

  Future<void> clearSyncQueue() async {
    final box = Hive.box(syncQueueBoxName);
    await box.clear();
  }

  Future<void> clearAll() async {
    await deleteUserData();
    await clearSyncQueue();
  }

  // --- Daily Progress Box ---
  DailyProgressModel? getDailyProgress(String dateKey) {
    try {
      final box = Hive.box<DailyProgressModel>(StorageKeys.dailyProgressBox);
      return box.get(dateKey);
    } catch (e) {
      debugPrint('Error getting daily progress from Hive: $e');
      return null;
    }
  }

  Future<void> saveDailyProgress(DailyProgressModel progress) async {
    try {
      final box = Hive.box<DailyProgressModel>(StorageKeys.dailyProgressBox);
      await box.put(progress.date, progress);
    } catch (e) {
      debugPrint('Error saving daily progress to Hive: $e');
    }
  }

  // --- Menstrual Cycle Box ---
  MenstrualCycleModel? getMenstrualCycle() {
    try {
      final box = Hive.box<MenstrualCycleModel>(StorageKeys.menstrualCycleBox);
      return box.get(currentMenstrualCycleKey);
    } catch (e) {
      debugPrint('Error getting menstrual cycle from Hive: $e');
      return null;
    }
  }

  Future<void> saveMenstrualCycle(MenstrualCycleModel cycle) async {
    try {
      final box = Hive.box<MenstrualCycleModel>(StorageKeys.menstrualCycleBox);
      await box.put(currentMenstrualCycleKey, cycle);
    } catch (e) {
      debugPrint('Error saving menstrual cycle to Hive: $e');
    }
  }
}

