import '../entities/journal_entity.dart';
import '../repositories/journal_repository.dart';

class SearchJournalsUseCase {
  final JournalRepository _repository;

  SearchJournalsUseCase(this._repository);

  Future<List<JournalEntity>> call(String query) {
    return _repository.search(query);
  }
}
