import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

class LoginUseCase {
  final AuthRepository repository;

  LoginUseCase(this.repository);

  Future<UserEntity> execute({
    required String email,
    required String password,
  }) async {
    if (email.trim().isEmpty) {
      throw Exception('Email address is required.');
    }
    if (password.length < 6) {
      throw Exception('Password must be at least 6 characters.');
    }

    return await repository.login(
      email: email.trim(),
      password: password,
    );
  }
}
