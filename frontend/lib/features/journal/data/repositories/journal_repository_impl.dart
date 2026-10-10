import '../../domain/entities/journal_entity.dart';
import '../../domain/repositories/journal_repository.dart';
import '../datasources/journal_local_datasource.dart';
import '../models/journal_model.dart';

class JournalRepositoryImpl implements JournalRepository {
  final JournalLocalDataSource _localDataSource;

  JournalRepositoryImpl(this._localDataSource);

  @override
  Future<void> create(JournalEntity journal) async {
    final model = JournalModel.fromEntity(journal);
    await _localDataSource.create(model);
  }

  @override
  Future<List<JournalEntity>> getAll() async {
    final models = await _localDataSource.getAll();
    return models.map((model) => model.toEntity()).toList();
  }

  @override
  Future<JournalEntity?> getById(String id) async {
    final model = await _localDataSource.getById(id);
    return model?.toEntity();
  }

  @override
  Future<void> update(JournalEntity journal) async {
    final model = JournalModel.fromEntity(journal);
    await _localDataSource.update(model);
  }

  @override
  Future<void> delete(String id) async {
    await _localDataSource.delete(id);
  }

  @override
  Future<List<JournalEntity>> search(String query) async {
    final models = await _localDataSource.search(query);
    return models.map((model) => model.toEntity()).toList();
  }
}
