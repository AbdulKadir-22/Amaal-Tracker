import '../../../../constants/enums/gender.dart';
import '../../../../core/storage/hive_storage_service.dart';
import '../models/user_profile_model.dart';

abstract class ProfileLocalDataSource {
  Future<void> saveProfile(UserProfileModel profile);
  UserProfileModel? getProfile({bool isGuest = false});
  Future<void> clearProfile();
}

class ProfileLocalDataSourceImpl implements ProfileLocalDataSource {
  final HiveStorageService _storageService;

  ProfileLocalDataSourceImpl({HiveStorageService? storageService})
      : _storageService = storageService ?? HiveStorageService();

  @override
  Future<void> saveProfile(UserProfileModel profile) async {
    final guestData = _storageService.getGuestData();
    if (profile.id == 'usr_guest' || (_storageService.getUserData() == null && guestData != null)) {
      await _storageService.saveGuestData(
        name: profile.name,
        gender: profile.gender,
        isComplete: true,
      );
      return;
    }
    await _storageService.saveUserData(profile.toJson());
  }

  @override
  UserProfileModel? getProfile({bool isGuest = false}) {
    if (isGuest) {
      final guestData = _storageService.getGuestData();
      if (guestData != null && (guestData['name'] as String? ?? '').isNotEmpty) {
        return UserProfileModel(
          id: 'usr_guest',
          name: guestData['name'] as String? ?? '',
          email: '',
          gender: guestData['gender'] as Gender?,
          dateOfBirth: null,
          country: null,
          isVerified: false,
          createdAt: DateTime.now(),
        );
      }
      return null;
    }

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
