import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

class VerifyEmailUseCase {
  final AuthRepository repository;

  VerifyEmailUseCase(this.repository);

  Future<UserEntity> execute({
    required String email,
    required String code,
    bool isPasswordReset = false,
  }) async {
    final cleanCode = code.replaceAll(' ', '');
    if (cleanCode.length != 6) {
      throw Exception('Verification code must contain exactly 6 digits.');
    }
    if (RegExp(r'^\d{6}$').hasMatch(cleanCode) == false) {
      throw Exception('Verification code must contain digits only.');
    }

    return await repository.verifyEmail(
      email: email.trim(),
      code: cleanCode,
      isPasswordReset: isPasswordReset,
    );
  }
}
