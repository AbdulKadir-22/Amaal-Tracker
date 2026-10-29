import '../repositories/salah_repository.dart';

class LogNaflPrayerUseCase {
  final SalahRepository _repository;

  const LogNaflPrayerUseCase(this._repository);

  Future<void> call({
    required String prayerId,
    required String dateKey,
    required int rakat,
    String? note,
  }) async {
    return _repository.logNaflPrayer(
      prayerId: prayerId,
      dateKey: dateKey,
      rakat: rakat,
      note: note,
    );
  }
}
