import 'package:flutter/foundation.dart';
import '../../../../constants/enums/gender.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/connectivity_service.dart';
import '../../../../core/storage/token_storage.dart';
import '../../../../core/sync/sync_service.dart';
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
    final hasSession = await tokenStorage.hasSession();
    if (!hasSession) {
      return null;
    }

    // First check local Hive database for cached profile
    final cachedUser = localDataSource.getUser();

    // If online, perform background sync / profile refresh
    if (connectivityService.isOnline) {
      _refreshProfileInBackground();
    }

    if (cachedUser != null) {
      return cachedUser;
    }

    // If no local cache exists but tokens exist and device is online, fetch remote profile
    if (connectivityService.isOnline) {
      try {
        if (remoteDataSource is ApiAuthRemoteDataSource) {
          final remoteUser =
              await (remoteDataSource as ApiAuthRemoteDataSource).getUserProfile();
          await localDataSource.saveUser(remoteUser);
          return remoteUser;
        }
      } catch (e) {
        debugPrint('Failed to fetch remote profile during session check: $e');
      }
    }

    return null;
  }

  Future<void> _refreshProfileInBackground() async {
    try {
      if (remoteDataSource is ApiAuthRemoteDataSource) {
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
    }
    return user;
  }

  @override
  Future<UserEntity> loginWithGoogle() async {
    final user = await remoteDataSource.loginWithGoogle();
    await localDataSource.saveUser(user);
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
  }) async {
    final payload = <String, dynamic>{};
    if (name != null) payload['name'] = name;
    if (gender != null) payload['gender'] = gender.value;

    final isOnline = connectivityService.isOnline;

    if (isOnline) {
      try {
        final updatedUser = await remoteDataSource.completeProfile(
          gender: gender?.value ?? Gender.male.value,
        );
        await localDataSource.saveUser(updatedUser);
        return updatedUser;
      } on NetworkException {
        // Fall back to offline flow if network failed mid-request
      }
    }

    // --- Offline-First Handling ---
    final currentUser = localDataSource.getUser() ??
        UserModel(
          id: 'usr_local',
          name: name ?? 'User',
          email: 'user@local.app',
          gender: gender?.value,
          isVerified: true,
          createdAt: DateTime.now(),
        );

    final updatedUser = UserModel(
      id: currentUser.id,
      name: name ?? currentUser.name,
      email: currentUser.email,
      gender: gender?.value ?? currentUser.gender,
      isVerified: currentUser.isVerified,
      createdAt: currentUser.createdAt,
    );

    // Save immediately to local Hive database so UI updates instantly offline
    await localDataSource.saveUser(updatedUser);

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
  Future<UserEntity?> getCachedUser() async {
    return localDataSource.getUser();
  }

  @override
  Future<void> logout() async {
    await tokenStorage.clearTokens();
    await localDataSource.clearAll();
  }
}
