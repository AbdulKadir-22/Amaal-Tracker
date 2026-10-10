import '../entities/journal_entity.dart';

abstract class JournalRepository {
  Future<void> create(JournalEntity journal);
  Future<List<JournalEntity>> getAll();
  Future<JournalEntity?> getById(String id);
  Future<void> update(JournalEntity journal);
  Future<void> delete(String id);
  Future<List<JournalEntity>> search(String query);
}
