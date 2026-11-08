import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../constants/enums/gender.dart';
import '../../constants/storage/storage_keys.dart';
import '../../features/home/data/models/menstrual_cycle_model.dart';
import '../sync/pending_sync_item.dart';

import '../../features/salah/data/salah_hive_registrar.dart';
import '../../features/zikr/data/zikr_hive_registrar.dart';
import '../../features/journal/data/journal_hive_registrar.dart';
import '../../features/habits/data/habit_hive_registrar.dart';
import '../../features/quran/data/quran_hive_registrar.dart';
import '../../features/notifications/data/notification_hive_registrar.dart';
import '../../features/dua/data/dua_hive_registrar.dart';

class HiveStorageService {
  static const String userBoxName = 'user_box';
  static const String syncQueueBoxName = 'sync_queue_box';
  static const String currentUserKey = 'current_user';
  static const String currentMenstrualCycleKey = 'current_menstrual_cycle';

  static Future<void> init() async {
    await Hive.initFlutter();

    if (!Hive.isAdapterRegistered(12)) {
      Hive.registerAdapter(MenstrualCycleEntryAdapter());
    }
    if (!Hive.isAdapterRegistered(11)) {
      Hive.registerAdapter(MenstrualCycleModelAdapter());
    }

    await Hive.openBox(userBoxName);
    await Hive.openBox(syncQueueBoxName);
    await Hive.openBox<MenstrualCycleModel>(StorageKeys.menstrualCycleBox);

    await SalahHiveRegistrar.registerAdaptersAndOpenBoxes();
    await ZikrHiveRegistrar.registerAdaptersAndOpenBoxes();
    await JournalHiveRegistrar.registerAndOpenBox();
    await HabitHiveRegistrar.registerAdaptersAndOpenBoxes();
    await QuranHiveRegistrar.registerAdaptersAndOpenBoxes();
    await NotificationHiveRegistrar.registerAdaptersAndOpenBoxes();
    await DuaHiveRegistrar.registerAdaptersAndOpenBoxes();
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

  Future<void> clearAuthSession() async {
    await deleteUserData();
    await clearSyncQueue();
  }

  Future<void> clearAll() async {
    await deleteUserData();
    await deleteGuestData();
    await clearSyncQueue();
  }

  // --- Guest Profile Local Storage ---
  Future<void> saveGuestData({
    String? name,
    Gender? gender,
    bool? isComplete,
  }) async {
    final box = Hive.box(userBoxName);
    await box.put(StorageKeys.isGuest, true);
    if (name != null) {
      await box.put(StorageKeys.guestName, name);
    }
    if (gender != null) {
      await box.put(StorageKeys.guestGender, gender.name);
    }
    if (isComplete != null) {
      await box.put(StorageKeys.isGuestComplete, isComplete);
    }
  }

  Map<String, dynamic>? getGuestData() {
    final box = Hive.box(userBoxName);
    final isGuest = box.get(StorageKeys.isGuest) as bool? ?? false;
    final name = box.get(StorageKeys.guestName) as String?;
    if (!isGuest && (name == null || name.isEmpty)) {
      return null;
    }

    final rawGender = box.get(StorageKeys.guestGender) as String?;
    Gender? gender;
    if (rawGender != null) {
      for (final g in Gender.values) {
        if (g.name == rawGender || g.value == rawGender) {
          gender = g;
          break;
        }
      }
    }

    final isComplete = box.get(StorageKeys.isGuestComplete) as bool? ?? false;

    return {
      'name': name ?? '',
      'gender': gender,
      'isComplete': isComplete,
    };
  }

  Future<void> deleteGuestData() async {
    final box = Hive.box(userBoxName);
    await box.delete(StorageKeys.isGuest);
    await box.delete(StorageKeys.guestName);
    await box.delete(StorageKeys.guestGender);
    await box.delete(StorageKeys.isGuestComplete);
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

