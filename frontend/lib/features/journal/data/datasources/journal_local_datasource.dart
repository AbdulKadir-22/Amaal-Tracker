import 'package:hive/hive.dart';
import '../models/journal_model.dart';

abstract class JournalLocalDataSource {
  Future<void> create(JournalModel journal);
  Future<List<JournalModel>> getAll();
  Future<JournalModel?> getById(String id);
  Future<void> update(JournalModel journal);
  Future<void> delete(String id);
  Future<List<JournalModel>> search(String query);
}

class JournalLocalDataSourceImpl implements JournalLocalDataSource {
  static const String _boxName = 'journal_box';

  Future<Box<JournalModel>> get _box async => await Hive.openBox<JournalModel>(_boxName);

  @override
  Future<void> create(JournalModel journal) async {
    final box = await _box;
    await box.put(journal.id, journal);
  }

  @override
  Future<List<JournalModel>> getAll() async {
    final box = await _box;
    return box.values.toList();
  }

  @override
  Future<JournalModel?> getById(String id) async {
    final box = await _box;
    return box.get(id);
  }

  @override
  Future<void> update(JournalModel journal) async {
    final box = await _box;
    await box.put(journal.id, journal);
  }

  @override
  Future<void> delete(String id) async {
    final box = await _box;
    await box.delete(id);
  }

  @override
  Future<List<JournalModel>> search(String query) async {
    final box = await _box;
    final lowerQuery = query.toLowerCase();
    return box.values.where((journal) {
      return journal.title.toLowerCase().contains(lowerQuery) ||
          journal.content.toLowerCase().contains(lowerQuery) ||
          journal.keyReflections.any((ref) => ref.toLowerCase().contains(lowerQuery));
    }).toList();
  }
}
