import '../entities/user_entity.dart';

abstract class AuthRepository {
  Future<UserEntity> login({
    required String emailOrPhone,
    required String password,
  });

  Future<UserEntity> signUp({
    required String name,
    required String emailOrPhone,
    required String password,
  });

  Future<UserEntity> loginWithGoogle();
}
