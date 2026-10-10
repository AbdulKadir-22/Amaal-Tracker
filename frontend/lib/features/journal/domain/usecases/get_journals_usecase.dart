import '../entities/journal_entity.dart';
import '../repositories/journal_repository.dart';

class GetJournalsUseCase {
  final JournalRepository _repository;

  GetJournalsUseCase(this._repository);

  Future<List<JournalEntity>> call() {
    return _repository.getAll();
  }
}
