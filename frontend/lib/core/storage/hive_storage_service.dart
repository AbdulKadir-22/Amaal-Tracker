import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../sync/pending_sync_item.dart';

class HiveStorageService {
  static const String userBoxName = 'user_box';
  static const String syncQueueBoxName = 'sync_queue_box';
  static const String currentUserKey = 'current_user';

  static Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox(userBoxName);
    await Hive.openBox(syncQueueBoxName);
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
}
