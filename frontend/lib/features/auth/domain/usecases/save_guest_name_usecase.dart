import '../repositories/auth_repository.dart';

class SaveGuestNameUseCase {
  final AuthRepository repository;

  SaveGuestNameUseCase(this.repository);

  Future<void> execute({required String name}) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('Name cannot be empty');
    }
    await repository.saveGuestName(trimmed);
  }
}

