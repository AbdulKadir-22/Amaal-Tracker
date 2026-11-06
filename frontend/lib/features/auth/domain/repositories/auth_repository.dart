import '../../../../constants/enums/gender.dart';
import '../entities/guest_profile_entity.dart';
import '../entities/user_entity.dart';

abstract class AuthRepository {
  Future<UserEntity?> checkExistingSession();

  Future<void> saveGuestName(String name);

  Future<void> completeGuestProfile({required Gender gender});

  GuestProfileEntity? getGuestProfile();

  Future<void> clearGuestProfile();

  Future<UserEntity> login({
    required String email,
    required String password,
  });

  Future<UserEntity> signUp({
    required String name,
    required String email,
    required String password,
  });

  Future<UserEntity> loginWithGoogle();

  Future<UserEntity> verifyEmail({
    required String email,
    required String code,
    bool isPasswordReset = false,
  });

  Future<void> resendVerificationCode({
    required String email,
  });

  Future<void> requestPasswordReset({
    required String email,
  });

  Future<void> resetPassword({
    required String email,
    required String newPassword,
  });

  Future<UserEntity> completeProfile({
    required Gender gender,
  });

  Future<UserEntity> updateProfile({
    String? name,
    Gender? gender,
    DateTime? dateOfBirth,
    String? country,
  });

  Future<UserEntity?> getCachedUser();

  Future<void> logout();
}
