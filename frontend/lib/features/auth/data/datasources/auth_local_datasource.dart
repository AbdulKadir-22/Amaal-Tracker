import '../../../../core/storage/hive_storage_service.dart';
import '../../../../core/sync/pending_sync_item.dart';
import '../models/user_model.dart';

abstract class AuthLocalDataSource {
  Future<void> saveUser(UserModel user);
  UserModel? getUser();
  Future<void> deleteUser();

  Future<void> savePendingSyncItem(PendingSyncItem item);
  List<PendingSyncItem> getPendingSyncQueue();
  Future<void> removePendingSyncItem(String id);
  Future<void> clearSyncQueue();
  Future<void> clearAll();
}

class HiveAuthLocalDataSource implements AuthLocalDataSource {
  final HiveStorageService _storageService;

  HiveAuthLocalDataSource({HiveStorageService? storageService})
      : _storageService = storageService ?? HiveStorageService();

  @override
  Future<void> saveUser(UserModel user) async {
    await _storageService.saveUserData(user.toJson());
  }

  @override
  UserModel? getUser() {
    final data = _storageService.getUserData();
    if (data != null) {
      return UserModel.fromJson(data);
    }
    return null;
  }

  @override
  Future<void> deleteUser() async {
    await _storageService.deleteUserData();
  }

  @override
  Future<void> savePendingSyncItem(PendingSyncItem item) async {
    await _storageService.savePendingSyncItem(item);
  }

  @override
  List<PendingSyncItem> getPendingSyncQueue() {
    return _storageService.getPendingSyncQueue();
  }

  @override
  Future<void> removePendingSyncItem(String id) async {
    await _storageService.removePendingSyncItem(id);
  }

  @override
  Future<void> clearSyncQueue() async {
    await _storageService.clearSyncQueue();
  }

  @override
  Future<void> clearAll() async {
    await _storageService.clearAll();
  }
}
