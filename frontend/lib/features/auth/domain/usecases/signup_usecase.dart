import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

class SignUpUseCase {
  final AuthRepository repository;

  SignUpUseCase(this.repository);

  Future<UserEntity> execute({
    required String name,
    required String emailOrPhone,
    required String password,
    required String confirmPassword,
  }) async {
    if (name.trim().isEmpty) {
      throw Exception('Please enter your name.');
    }
    if (emailOrPhone.trim().isEmpty) {
      throw Exception('Please enter a valid email or phone number.');
    }
    if (password.length < 6) {
      throw Exception('Password must be at least 6 characters.');
    }
    if (password != confirmPassword) {
      throw Exception('Passwords do not match.');
    }

    return await repository.signUp(
      name: name.trim(),
      emailOrPhone: emailOrPhone.trim(),
      password: password,
    );
  }
}
