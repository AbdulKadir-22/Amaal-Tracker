import '../entities/journal_entity.dart';
import '../repositories/journal_repository.dart';

class UpdateJournalUseCase {
  final JournalRepository _repository;

  UpdateJournalUseCase(this._repository);

  Future<void> call(JournalEntity journal) {
    return _repository.update(journal);
  }
}
