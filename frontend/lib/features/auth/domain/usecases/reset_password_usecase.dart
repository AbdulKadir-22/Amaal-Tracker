import '../repositories/auth_repository.dart';

class ResetPasswordUseCase {
  final AuthRepository repository;

  ResetPasswordUseCase(this.repository);

  Future<void> execute({
    required String email,
    required String newPassword,
    required String confirmPassword,
  }) async {
    final trimmedEmail = email.trim();
    if (trimmedEmail.isEmpty) {
      throw Exception('Email address is required');
    }

    if (newPassword.length < 8) {
      throw Exception('Password must be at least 8 characters');
    }

    if (newPassword != confirmPassword) {
      throw Exception('Passwords do not match');
    }

    return await repository.resetPassword(
      email: trimmedEmail,
      newPassword: newPassword,
    );
  }
}
