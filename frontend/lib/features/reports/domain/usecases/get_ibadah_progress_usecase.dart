import '../models/ibadah_progress.dart';
import '../models/report_date_range.dart';
import '../repositories/reports_repository.dart';

/// Use case to fetch progress across all ibadah modules for a given [ReportDateRange].
///
/// Business rules:
/// - Guarantees exactly five items returned in a fixed canonical order:
///   1. [IbadahType.salah] (unit: [IbadahUnit.prayers], default target: 5)
///   2. [IbadahType.quran] (unit: [IbadahUnit.pages], default target: 20)
///   3. [IbadahType.dhikr] (unit: [IbadahUnit.count], default target: 500)
///   4. [IbadahType.duas] (unit: [IbadahUnit.duas], default target: 5)
///   5. [IbadahType.habits] (unit: [IbadahUnit.habits], default target: 0)
/// - Fills in zero-completed defaults if the underlying repository returns an incomplete list.
class GetIbadahProgressUseCase {
  final ReportsRepository _repository;

  const GetIbadahProgressUseCase(this._repository);

  static const List<IbadahType> _canonicalOrder = [
    IbadahType.salah,
    IbadahType.quran,
    IbadahType.dhikr,
    IbadahType.duas,
    IbadahType.habits,
  ];

  static const Map<IbadahType, IbadahUnit> _defaultUnits = {
    IbadahType.salah: IbadahUnit.prayers,
    IbadahType.quran: IbadahUnit.pages,
    IbadahType.dhikr: IbadahUnit.count,
    IbadahType.duas: IbadahUnit.duas,
    IbadahType.habits: IbadahUnit.habits,
  };

  /// Fetches ibadah progress for [range], ensuring all 5 types are present in canonical order.
  Future<List<IbadahProgress>> call(ReportDateRange range) async {
    final rawList = await _repository.getIbadahProgress(range);

    final map = <IbadahType, IbadahProgress>{};
    for (final item in rawList) {
      map[item.type] = item;
    }

    return _canonicalOrder.map((type) {
      final existing = map[type];
      if (existing != null) {
        return existing;
      }

      // Fallback default if repository omitted this type
      return IbadahProgress(
        type: type,
        completed: 0,
        target: 0,
        unit: _defaultUnits[type] ?? IbadahUnit.count,
      );
    }).toList();
  }
}
