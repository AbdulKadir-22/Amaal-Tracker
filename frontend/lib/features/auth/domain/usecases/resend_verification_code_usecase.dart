import '../repositories/auth_repository.dart';

class ResendVerificationCodeUseCase {
  final AuthRepository repository;

  ResendVerificationCodeUseCase(this.repository);

  Future<void> execute({
    required String email,
  }) async {
    if (email.trim().isEmpty) {
      throw Exception('Email address is required.');
    }
    return await repository.resendVerificationCode(
      email: email.trim(),
    );
  }
}
