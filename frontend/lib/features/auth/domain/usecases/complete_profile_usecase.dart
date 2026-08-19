import '../../../../constants/enums/gender.dart';
import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

class CompleteProfileUseCase {
  final AuthRepository repository;

  CompleteProfileUseCase(this.repository);

  Future<UserEntity> execute({required Gender gender}) async {
    return await repository.completeProfile(gender: gender);
  }
}
