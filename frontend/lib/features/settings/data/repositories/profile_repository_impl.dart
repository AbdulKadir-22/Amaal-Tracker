import '../../../../constants/enums/gender.dart';
import '../../../../core/network/api_client.dart';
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
  Future<UserProfileEntity?> getProfile({bool isGuest = false}) async {
    return localDataSource.getProfile(isGuest: isGuest);
  }

  @override
  Future<UserProfileEntity> updateProfile({
    String? name,
    Gender? gender,
    DateTime? dateOfBirth,
    String? country,
  }) async {
    final current = localDataSource.getProfile();
    final bool isGuest = current == null || current.id == 'usr_guest';

    final effectiveGender = gender ?? current?.gender;
    final effectiveDob = dateOfBirth ?? current?.dateOfBirth;
    final effectiveCountry = country ?? current?.country;

    final updatedModel = UserProfileModel(
      id: current != null ? current.id : (isGuest ? 'usr_guest' : 'usr_local'),
      name: name ?? (current != null ? current.name : (isGuest ? 'Guest' : 'User')),
      email: isGuest ? '' : current.email,
      gender: effectiveGender,
      dateOfBirth: effectiveDob,
      country: effectiveCountry,
      isVerified: current != null ? current.isVerified : (!isGuest),
      createdAt: current != null ? current.createdAt : DateTime.now(),
    );

    // 1. Save to local Hive immediately (optimistic UI update)
    await localDataSource.saveProfile(updatedModel);

    // If guest mode, do not sync with remote or enqueue background sync
    if (isGuest) {
      return updatedModel;
    }

    // Prepare sync payload (latest values coalesce by actionType/id)
    final payload = <String, dynamic>{};
    if (name != null) payload['name'] = name;
    if (effectiveGender != null) payload['gender'] = effectiveGender.value;
    if (effectiveDob != null) payload['date_of_birth'] = effectiveDob.toIso8601String();
    if (effectiveCountry != null) payload['country'] = effectiveCountry;

    // 2. Sync with remote if connected
    if (connectivityService.isOnline) {
      try {
        final remoteProfile = await remoteDataSource.updateProfile(
          name: name,
          gender: effectiveGender,
          dateOfBirth: effectiveDob,
          country: effectiveCountry,
        );
        // On success, save the server-confirmed response
        await localDataSource.saveProfile(remoteProfile);
        return remoteProfile;
      } on ApiException catch (e) {
        // If 4xx client/validation rejection: revert to previous and throw
        final code = e.statusCode;
        if (code != null && code >= 400 && code < 500 && code != 408) {
          if (!isGuest) {
            await localDataSource.saveProfile(current);
          }
          rethrow;
        }
        // Other network/server errors fall through to offline sync queue
      } catch (_) {
        // Fall back to offline queue on unexpected network failure
      }
    }

    // 3. Queue offline sync with coalescing (one UPDATE_PROFILE item in queue)
    await syncService.enqueueAction(
      actionType: 'UPDATE_PROFILE',
      endpoint: '/user/profile',
      method: 'PATCH',
      payload: payload,
    );

    return updatedModel;
  }
}
