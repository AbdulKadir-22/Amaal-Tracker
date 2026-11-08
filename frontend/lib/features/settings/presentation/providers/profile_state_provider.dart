import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/di/providers.dart';
import '../../../../constants/enums/gender.dart';
import '../../../auth/presentation/providers/auth_state_provider.dart';
import '../../data/datasources/profile_local_datasource.dart';
import '../../data/datasources/profile_remote_datasource.dart';
import '../../data/models/user_profile_model.dart';
import '../../data/repositories/profile_repository_impl.dart';
import '../../domain/entities/user_profile_entity.dart';
import '../../domain/repositories/profile_repository.dart';

final profileLocalDataSourceProvider = Provider<ProfileLocalDataSource>((ref) {
  return ProfileLocalDataSourceImpl(storageService: ref.watch(hiveStorageServiceProvider));
});

final profileRemoteDataSourceProvider = Provider<ProfileRemoteDataSource>((ref) {
  return ProfileRemoteDataSourceImpl(apiClient: ref.watch(apiClientProvider));
});

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return ProfileRepositoryImpl(
    localDataSource: ref.watch(profileLocalDataSourceProvider),
    remoteDataSource: ref.watch(profileRemoteDataSourceProvider),
    connectivityService: ref.watch(connectivityServiceProvider),
    syncService: ref.watch(syncServiceProvider),
  );
});

abstract class ProfileState {
  const ProfileState();
}

class ProfileInitial extends ProfileState {
  const ProfileInitial();
}

class ProfileLoading extends ProfileState {
  const ProfileLoading();
}

class ProfileLoaded extends ProfileState {
  final UserProfileEntity profile;
  const ProfileLoaded(this.profile);
}

class ProfileError extends ProfileState {
  final String message;
  const ProfileError(this.message);
}

class ProfileStateNotifier extends StateNotifier<ProfileState> {
  final ProfileRepository _repository;
  final Ref _ref;

  ProfileStateNotifier(this._repository, this._ref) : super(const ProfileInitial()) {
    loadProfile();
  }

  Future<void> loadProfile() async {
    final authState = _ref.read(authStateNotifierProvider);
    final isGuest = authState is AuthGuest;
    final cached = await _repository.getProfile(isGuest: isGuest);
    if (cached != null) {
      state = ProfileLoaded(cached);
    } else {
      // Fallback from authStateNotifier
      if (authState is AuthAuthenticated) {
        final profile = UserProfileModel.fromUserEntity(authState.user);
        await _repository.updateProfile(
          name: profile.name,
          gender: profile.gender,
          dateOfBirth: profile.dateOfBirth,
          country: profile.country,
        );
        state = ProfileLoaded(profile);
      } else if (authState is AuthGuest) {
        final profile = UserProfileModel(
          id: 'usr_guest',
          name: authState.name,
          email: '',
          gender: authState.gender,
          dateOfBirth: null,
          country: null,
          isVerified: false,
          createdAt: DateTime.now(),
        );
        state = ProfileLoaded(profile);
      }
    }
  }

  Future<bool> updateProfile({
    String? name,
    Gender? gender,
    DateTime? dateOfBirth,
    String? country,
  }) async {
    state = const ProfileLoading();
    try {
      final updated = await _repository.updateProfile(
        name: name,
        gender: gender,
        dateOfBirth: dateOfBirth,
        country: country,
      );
      state = ProfileLoaded(updated);

      // Keep AuthStateNotifierProvider in sync
      final authNotifier = _ref.read(authStateNotifierProvider.notifier);
      await authNotifier.updateProfile(
        name: name,
        gender: gender,
        dateOfBirth: dateOfBirth,
        country: country,
      );

      return true;
    } catch (e) {
      state = ProfileError(e.toString());
      return false;
    }
  }
}

final profileStateNotifierProvider =
    StateNotifierProvider<ProfileStateNotifier, ProfileState>((ref) {
  final repository = ref.watch(profileRepositoryProvider);
  return ProfileStateNotifier(repository, ref);
});
