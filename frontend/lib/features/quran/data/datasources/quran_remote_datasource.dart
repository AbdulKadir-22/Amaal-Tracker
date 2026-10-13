abstract class QuranRemoteDatasource {
  Future<void> syncTranslations();
  Future<void> syncAudio();
}

class QuranRemoteDatasourceImpl implements QuranRemoteDatasource {
  @override
  Future<void> syncTranslations() {
    throw UnimplementedError('QuranRemoteDatasource.syncTranslations is not yet implemented.');
  }

  @override
  Future<void> syncAudio() {
    throw UnimplementedError('QuranRemoteDatasource.syncAudio is not yet implemented.');
  }
}
