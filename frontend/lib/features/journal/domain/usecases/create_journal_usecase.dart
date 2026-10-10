import '../entities/journal_entity.dart';
import '../repositories/journal_repository.dart';

class CreateJournalUseCase {
  final JournalRepository _repository;

  CreateJournalUseCase(this._repository);

  Future<void> call(JournalEntity journal) {
    return _repository.create(journal);
  }
}
