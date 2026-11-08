import '../../../../constants/enums/gender.dart';
import '../../../../core/storage/hive_storage_service.dart';
import '../../../../core/sync/pending_sync_item.dart';
import '../../domain/entities/guest_profile_entity.dart';
import '../models/user_model.dart';

abstract class AuthLocalDataSource {
  Future<void> saveUser(UserModel user);
  UserModel? getUser();
  Future<void> deleteUser();

  Future<void> saveGuestProfile({
    required String name,
    Gender? gender,
    bool isComplete = false,
  });
  Future<void> saveGuestGender(Gender gender);
  GuestProfileEntity? getGuestProfile();
  Future<void> clearGuestProfile();

  Future<void> savePendingSyncItem(PendingSyncItem item);
  List<PendingSyncItem> getPendingSyncQueue();
  Future<void> removePendingSyncItem(String id);
  Future<void> clearSyncQueue();
  Future<void> clearAuthSession();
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
  Future<void> saveGuestProfile({
    required String name,
    Gender? gender,
    bool isComplete = false,
  }) async {
    await _storageService.saveGuestData(
      name: name,
      gender: gender,
      isComplete: isComplete,
    );
  }

  @override
  Future<void> saveGuestGender(Gender gender) async {
    await _storageService.saveGuestData(
      gender: gender,
      isComplete: true,
    );
  }

  @override
  GuestProfileEntity? getGuestProfile() {
    final data = _storageService.getGuestData();
    if (data == null) return null;
    return GuestProfileEntity(
      name: data['name'] as String? ?? '',
      gender: data['gender'] as Gender?,
      isComplete: data['isComplete'] as bool? ?? false,
    );
  }

  @override
  Future<void> clearGuestProfile() async {
    await _storageService.deleteGuestData();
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
  Future<void> clearAuthSession() async {
    await _storageService.clearAuthSession();
  }

  @override
  Future<void> clearAll() async {
    await _storageService.clearAll();
  }
}
