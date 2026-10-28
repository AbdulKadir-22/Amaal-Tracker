import '../../../../core/storage/hive_storage_service.dart';
import '../models/user_profile_model.dart';

abstract class ProfileLocalDataSource {
  Future<void> saveProfile(UserProfileModel profile);
  UserProfileModel? getProfile();
  Future<void> clearProfile();
}

class ProfileLocalDataSourceImpl implements ProfileLocalDataSource {
  final HiveStorageService _storageService;

  ProfileLocalDataSourceImpl({HiveStorageService? storageService})
      : _storageService = storageService ?? HiveStorageService();

  @override
  Future<void> saveProfile(UserProfileModel profile) async {
    await _storageService.saveUserData(profile.toJson());
  }

  @override
  UserProfileModel? getProfile() {
    final data = _storageService.getUserData();
    if (data != null) {
      return UserProfileModel.fromJson(data);
    }
    return null;
  }

  @override
  Future<void> clearProfile() async {
    await _storageService.deleteUserData();
  }
}
