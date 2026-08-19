import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

class SocialLoginUseCase {
  final AuthRepository repository;

  SocialLoginUseCase(this.repository);

  Future<UserEntity> executeGoogle() async {
    return await repository.loginWithGoogle();
  }
}
