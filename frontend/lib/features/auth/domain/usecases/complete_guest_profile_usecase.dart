import '../../../../constants/enums/gender.dart';
import '../repositories/auth_repository.dart';

class CompleteGuestProfileUseCase {
  final AuthRepository repository;

  CompleteGuestProfileUseCase(this.repository);

  Future<void> execute({required Gender gender}) async {
    await repository.completeGuestProfile(gender: gender);
  }
}

