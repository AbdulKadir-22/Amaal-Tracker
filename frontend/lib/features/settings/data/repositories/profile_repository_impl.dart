import '../../../../constants/enums/gender.dart';
import '../../../../core/network/connectivity_service.dart';
import '../../../../core/sync/sync_service.dart';
import '../../domain/entities/user_profile_entity.dart';
import '../../domain/repositories/profile_repository.dart';
import '../datasources/profile_local_datasource.dart';
import '../datasources/profile_remote_datasource.dart';
import '../models/user_profile_model.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  final ProfileLocalDataSource localDataSource;
  final ProfileRemoteDataSource remoteDataSource;
  final ConnectivityService connectivityService;
  final SyncService syncService;

  ProfileRepositoryImpl({
    required this.localDataSource,
    required this.remoteDataSource,
    required this.connectivityService,
    required this.syncService,
  });

  @override
  Future<UserProfileEntity?> getProfile() async {
    return localDataSource.getProfile();
  }

  @override
  Future<UserProfileEntity> updateProfile({
    String? name,
    Gender? gender,
    DateTime? dateOfBirth,
    String? country,
  }) async {
    final current = localDataSource.getProfile();
    final isGuest = current?.id == 'usr_guest';

    final effectiveGender = gender ?? current?.gender;
    final effectiveDob = dateOfBirth ?? current?.dateOfBirth;
    final effectiveCountry = country ?? current?.country;

    final updatedModel = UserProfileModel(
      id: current?.id ?? (isGuest ? 'usr_guest' : 'usr_local'),
      name: name ?? current?.name ?? 'User',
      email: current?.email ?? '',
      gender: effectiveGender,
      dateOfBirth: effectiveDob,
      country: effectiveCountry,
      isVerified: current?.isVerified ?? (!isGuest),
      createdAt: current?.createdAt ?? DateTime.now(),
    );

    // 1. Save to local Hive immediately
    await localDataSource.saveProfile(updatedModel);

    // If guest mode, do not sync with remote or enqueue background sync
    if (isGuest) {
      return updatedModel;
    }

    // 2. Sync with remote if connected
    if (connectivityService.isOnline) {
      try {
        final remoteProfile = await remoteDataSource.updateProfile(
          name: name,
          gender: effectiveGender,
          dateOfBirth: effectiveDob,
          country: effectiveCountry,
        );
        await localDataSource.saveProfile(remoteProfile);
        return remoteProfile;
      } catch (_) {
        // Fall back to local model on network error
      }
    }

    // 3. Queue offline sync
    final payload = <String, dynamic>{};
    if (name != null) payload['name'] = name;
    if (effectiveGender != null) payload['gender'] = effectiveGender.value;
    if (effectiveDob != null) payload['date_of_birth'] = effectiveDob.toIso8601String();
    if (effectiveCountry != null) payload['country'] = effectiveCountry;

    await syncService.enqueueAction(
      actionType: 'UPDATE_PROFILE',
      endpoint: '/user/profile',
      method: 'PATCH',
      payload: payload,
    );

    return updatedModel;
  }
}
