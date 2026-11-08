import 'package:flutter/foundation.dart';
import '../../../../constants/enums/gender.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/connectivity_service.dart';
import '../../../../core/storage/token_storage.dart';
import '../../../../core/sync/sync_service.dart';
import '../../domain/entities/guest_profile_entity.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_datasource.dart';
import '../datasources/auth_remote_datasource.dart';
import '../datasources/api_auth_remote_datasource.dart';
import '../models/user_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final AuthLocalDataSource localDataSource;
  final TokenStorage tokenStorage;
  final ConnectivityService connectivityService;
  final SyncService syncService;

  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.tokenStorage,
    required this.connectivityService,
    required this.syncService,
  });

  @override
  Future<UserEntity?> checkExistingSession() async {
    final hasToken = await tokenStorage.hasSession();
    final cachedUser = localDataSource.getUser();

    if (hasToken && cachedUser != null) {
      // Refresh profile in background asynchronously if online
      if (connectivityService.isOnline) {
        _refreshProfileInBackground();
      }
      return cachedUser;
    }
    
    // If no valid token or no cached user, return null
    return null;
  }

  Future<void> _refreshProfileInBackground() async {
    try {
      if (remoteDataSource is ApiAuthRemoteDataSource) {
        // If there's a pending profile update in the queue, do not overwrite it with stale remote profile!
        final pending = localDataSource.getPendingSyncQueue();
        final hasPendingProfileUpdate = pending.any((item) => item.actionType == 'UPDATE_PROFILE');
        if (hasPendingProfileUpdate) {
          debugPrint('Background profile refresh skipped: local profile update is pending sync.');
          return;
        }

        final remoteUser =
            await (remoteDataSource as ApiAuthRemoteDataSource).getUserProfile();
        await localDataSource.saveUser(remoteUser);
      }
    } catch (e) {
      debugPrint('Background profile refresh skipped: $e');
    }
  }

  @override
  Future<UserEntity> login({
    required String email,
    required String password,
  }) async {
    final user = await remoteDataSource.login(
      email: email,
      password: password,
    );
    await localDataSource.saveUser(user);
    // TODO(backend): When upgrading from guest to registered account, trigger guest-to-account remote data sync here.
    // Local Hive data (salah, habits, journal, zikr, quran progress) is preserved untouched.
    await clearGuestProfile();
    return user;
  }

  @override
  Future<UserEntity> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    final user = await remoteDataSource.signUp(
      name: name,
      email: email,
      password: password,
    );
    if (user.id.isNotEmpty) {
      await localDataSource.saveUser(user);
      // TODO(backend): When upgrading from guest to registered account, trigger guest-to-account remote data sync here.
      // Local Hive data (salah, habits, journal, zikr, quran progress) is preserved untouched.
      await clearGuestProfile();
    }
    return user;
  }

  @override
  Future<UserEntity> loginWithGoogle() async {
    final user = await remoteDataSource.loginWithGoogle();
    await localDataSource.saveUser(user);
    // TODO(backend): When upgrading from guest to registered account, trigger guest-to-account remote data sync here.
    // Local Hive data (salah, habits, journal, zikr, quran progress) is preserved untouched.
    await clearGuestProfile();
    return user;
  }

  @override
  Future<UserEntity> verifyEmail({
    required String email,
    required String code,
    bool isPasswordReset = false,
  }) async {
    final user = await remoteDataSource.verifyEmail(
      email: email,
      code: code,
      isPasswordReset: isPasswordReset,
    );
    if (!isPasswordReset && user.id.isNotEmpty) {
      await localDataSource.saveUser(user);
      // TODO(backend): When upgrading from guest to registered account, trigger guest-to-account remote data sync here.
      // Local Hive data (salah, habits, journal, zikr, quran progress) is preserved untouched.
      await clearGuestProfile();
    }
    return user;
  }

  @override
  Future<void> resendVerificationCode({
    required String email,
  }) async {
    await remoteDataSource.resendVerificationCode(email: email);
  }

  @override
  Future<void> requestPasswordReset({
    required String email,
  }) async {
    await remoteDataSource.requestPasswordReset(email: email);
  }

  @override
  Future<void> resetPassword({
    required String email,
    required String newPassword,
  }) async {
    await remoteDataSource.resetPassword(
      email: email,
      newPassword: newPassword,
    );
  }

  @override
  Future<UserEntity> completeProfile({
    required Gender gender,
  }) async {
    return updateProfile(gender: gender);
  }

  @override
  Future<UserEntity> updateProfile({
    String? name,
    Gender? gender,
    DateTime? dateOfBirth,
    String? country,
  }) async {
    final currentUser = localDataSource.getUser();
    
    final effectiveGender = gender ?? currentUser?.gender;
    final effectiveDob = dateOfBirth ?? currentUser?.dateOfBirth;
    final effectiveCountry = country ?? currentUser?.country;
    
    final payload = <String, dynamic>{};
    if (name != null) payload['name'] = name;
    if (effectiveGender != null) payload['gender'] = effectiveGender.value;
    if (effectiveDob != null) payload['date_of_birth'] = effectiveDob.toIso8601String();
    if (effectiveCountry != null) payload['country'] = effectiveCountry;

    final offlineCurrentUser = currentUser ??
        UserModel(
          id: 'usr_local',
          name: name ?? 'User',
          email: 'user@local.app',
          gender: effectiveGender,
          dateOfBirth: effectiveDob,
          country: effectiveCountry,
          isVerified: true,
          createdAt: DateTime.now(),
        );

    final updatedUser = UserModel(
      id: offlineCurrentUser.id,
      name: name ?? offlineCurrentUser.name,
      email: offlineCurrentUser.email,
      gender: effectiveGender,
      dateOfBirth: effectiveDob,
      country: effectiveCountry,
      isVerified: offlineCurrentUser.isVerified,
      createdAt: offlineCurrentUser.createdAt,
    );

    // Save immediately to local Hive database so UI updates instantly offline
    await localDataSource.saveUser(updatedUser);

    final isOnline = connectivityService.isOnline;
    if (isOnline) {
      try {
        final remoteUser = await remoteDataSource.completeProfile(
          gender: effectiveGender?.value ?? Gender.male.value,
        );
        // Merge local extra fields (DOB, Country) with remote response
        final mergedUser = UserModel(
          id: remoteUser.id,
          name: remoteUser.name.isNotEmpty ? remoteUser.name : updatedUser.name,
          email: remoteUser.email.isNotEmpty ? remoteUser.email : updatedUser.email,
          gender: remoteUser.gender ?? updatedUser.gender,
          dateOfBirth: remoteUser.dateOfBirth ?? updatedUser.dateOfBirth,
          country: remoteUser.country ?? updatedUser.country,
          isVerified: remoteUser.isVerified,
          createdAt: remoteUser.createdAt,
        );
        await localDataSource.saveUser(mergedUser);
        return mergedUser;
      } on ApiException catch (e) {
        if (e.statusCode != null && e.statusCode! >= 400 && e.statusCode! < 500 && e.statusCode != 408) {
          if (currentUser != null) {
            await localDataSource.saveUser(currentUser);
          }
          rethrow;
        }
      } catch (_) {
        // Fall back to offline flow if network failed mid-request
      }
    }

    // Enqueue pending synchronization action for automatic background sync when reconnected
    await syncService.enqueueAction(
      actionType: 'UPDATE_PROFILE',
      endpoint: '/user/profile',
      method: 'PATCH',
      payload: payload,
    );

    return updatedUser;
  }

  @override
  Future<void> saveGuestName(String name) async {
    await localDataSource.saveGuestProfile(
      name: name,
      isComplete: false,
    );
  }

  @override
  Future<void> completeGuestProfile({required Gender gender}) async {
    await localDataSource.saveGuestGender(gender);
  }

  @override
  GuestProfileEntity? getGuestProfile() {
    return localDataSource.getGuestProfile();
  }

  @override
  Future<void> clearGuestProfile() async {
    await localDataSource.clearGuestProfile();
  }

  @override
  Future<UserEntity?> getCachedUser() async {
    return localDataSource.getUser();
  }

  @override
  Future<void> logout() async {
    await tokenStorage.clearTokens();
    await localDataSource.clearAuthSession();
  }
}
