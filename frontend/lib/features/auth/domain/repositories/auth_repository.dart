import '../entities/user_entity.dart';

abstract class AuthRepository {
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
  });

  Future<void> resendVerificationCode({
    required String email,
  });
}
