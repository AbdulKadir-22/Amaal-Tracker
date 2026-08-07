import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

class LoginUseCase {
  final AuthRepository repository;

  LoginUseCase(this.repository);

  Future<UserEntity> execute({
    required String emailOrPhone,
    required String password,
  }) async {
    if (emailOrPhone.trim().isEmpty) {
      throw Exception('Email or phone number is required.');
    }
    if (password.length < 6) {
      throw Exception('Password must be at least 6 characters.');
    }

    return await repository.login(
      emailOrPhone: emailOrPhone.trim(),
      password: password,
    );
  }
}
