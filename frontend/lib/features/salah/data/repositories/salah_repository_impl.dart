import 'package:adhan/adhan.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../../../constants/app_constants.dart';
import '../../../../constants/enums/gender.dart';
import '../../../../constants/storage/storage_keys.dart';
import '../../../../core/storage/hive_storage_service.dart';
import '../../domain/models/streak_result.dart';
import '../../domain/repositories/salah_repository.dart';
import '../../domain/usecases/calculate_streak_usecase.dart';
import '../models/daily_prayer_log.dart';
import '../models/nafl_log_model.dart';
import '../models/nafl_prayer_model.dart';
import '../models/nafl_user_pref_model.dart';
import '../models/prayer_component_entry.dart';
import '../models/prayer_entry.dart';
import '../models/prayer_status.dart';
import '../models/prayer_type.dart';
import '../salah_hive_registrar.dart';
import '../../domain/entities/nafl_log_entity.dart';
import '../../domain/entities/nafl_prayer_entity.dart';
import '../../domain/entities/nafl_user_pref_entity.dart';

class SalahRepositoryImpl implements SalahRepository {
  final HiveStorageService _storageService;
  final CalculateStreakUseCase _calculateStreakUseCase;
  final Box<PrayerEntry>? _entriesBoxOverride;
  final Box<DailyPrayerLog>? _logsBoxOverride;
  final Box<NaflPrayerModel>? _naflCatalogBoxOverride;
  final Box<NaflLogModel>? _naflLogsBoxOverride;
  final Box<NaflUserPrefModel>? _naflUserPrefBoxOverride;

  // Fallback coordinates (Mecca) when device location is unavailable.
  static const double defaultLat = AppConstants.kaabaLatitude;
  static const double defaultLng = AppConstants.kaabaLongitude;

  SalahRepositoryImpl({
    required HiveStorageService storageService,
    CalculateStreakUseCase calculateStreakUseCase = const CalculateStreakUseCase(),
    Box<PrayerEntry>? entriesBox,
    Box<DailyPrayerLog>? logsBox,
    Box<NaflPrayerModel>? naflCatalogBox,
    Box<NaflLogModel>? naflLogsBox,
    Box<NaflUserPrefModel>? naflUserPrefBox,
  })  : _storageService = storageService,
        _calculateStreakUseCase = calculateStreakUseCase,
        _entriesBoxOverride = entriesBox,
        _logsBoxOverride = logsBox,
        _naflCatalogBoxOverride = naflCatalogBox,
        _naflLogsBoxOverride = naflLogsBox,
        _naflUserPrefBoxOverride = naflUserPrefBox;

  Box<PrayerEntry> get _entriesBox =>
      _entriesBoxOverride ?? Hive.box<PrayerEntry>(StorageKeys.salahPrayerEntriesBox);

  Box<DailyPrayerLog> get _logsBox =>
      _logsBoxOverride ?? Hive.box<DailyPrayerLog>(StorageKeys.salahDailyLogsBox);

  Box<NaflPrayerModel> get _naflCatalogBox =>
      _naflCatalogBoxOverride ?? Hive.box<NaflPrayerModel>(StorageKeys.naflCatalogBox);

  Box<NaflLogModel> get _naflLogsBox =>
      _naflLogsBoxOverride ?? Hive.box<NaflLogModel>(StorageKeys.naflLogsBox);

  Box<NaflUserPrefModel> get _naflUserPrefBox =>
      _naflUserPrefBoxOverride ?? Hive.box<NaflUserPrefModel>(StorageKeys.naflUserPrefBox);

  @override
  Future<bool> isTodayPeriodMode({DateTime? date}) async {
    try {
      final userData = _storageService.getUserData();
      if (userData == null || userData['gender'] != 'female') {
        return false;
      }
    } catch (_) {
      return false;
    }

    final cycle = _storageService.getMenstrualCycle();
    if (cycle == null || !cycle.isActive) return false;

    final targetDate = _normalizeDate(date ?? DateTime.now());
    if (cycle.startDate != null) {
      final start = _normalizeDate(cycle.startDate!);
      if (targetDate.isBefore(start)) return false;
      if (cycle.expectedEndDate != null) {
        final end = _normalizeDate(cycle.expectedEndDate!);
        if (targetDate.isAfter(end)) return false;
      }
    }
    return cycle.isActive;
  }

  @override
  Future<List<PrayerEntry>> getTodayPrayers({
    double? latitude,
    double? longitude,
  }) async {
    final today = _normalizeDate(DateTime.now());
    final dateStr = _dateKey(today);

    final isPeriod = await isTodayPeriodMode();
    final log = _logsBox.get(dateStr);

    final lat = latitude ?? log?.latitude ?? defaultLat;
    final lng = longitude ?? log?.longitude ?? defaultLng;

    if (log != null && log.prayerEntryIds.isNotEmpty) {
      final entries = <PrayerEntry>[];
      for (final id in log.prayerEntryIds) {
        final entry = _entriesBox.get(id);
        if (entry != null) {
          entries.add(entry);
        }
      }
      if (entries.length == 5) {
        // If period mode status of the log has changed, sync entries without overwriting completed/qadha prayers
        final cycle = _storageService.getMenstrualCycle();
        final startMoment = cycle?.startDate;
        
        List<PrayerEntry> currentEntries = entries;
        bool logUpdated = false;
        
        if (log.isPeriodMode != isPeriod || isPeriod) {
          final updatedEntries = <PrayerEntry>[];
          for (final entry in entries) {
            PrayerEntry updated = entry;
            if (isPeriod) {
              final isBeforeStart = startMoment != null && entry.scheduledTime.isBefore(startMoment);
              final isCompletedBefore = isBeforeStart || entry.isPerformed;
              
              if (!isCompletedBefore && entry.status != PrayerStatus.exempted) {
                updated = entry.copyWith(
                  status: PrayerStatus.exempted,
                  isDirty: true,
                  updatedAt: DateTime.now(),
                );
                await _entriesBox.put(updated.id, updated);
              }
            } else {
              if (entry.status == PrayerStatus.exempted) {
                updated = entry.copyWith(
                  status: PrayerStatus.notStarted,
                  isDirty: true,
                  updatedAt: DateTime.now(),
                );
                await _entriesBox.put(updated.id, updated);
              }
            }
            updatedEntries.add(updated);
          }
          currentEntries = updatedEntries;
          if (log.isPeriodMode != isPeriod) {
            logUpdated = true;
          }
        }

        if (_sameLocation(log.latitude, log.longitude, lat, lng) && !logUpdated) {
          return currentEntries;
        }
        
        final finalLog = log.copyWith(isPeriodMode: isPeriod, latitude: lat, longitude: lng);
        return _retimeEntries(currentEntries, finalLog, dateStr, today, lat, lng);
      }
    }

    // Generate today's 5 prayer entries
    final isFriday = today.weekday == DateTime.friday;
    Gender userGender = Gender.male;
    try {
      final userData = _storageService.getUserData();
      if (userData != null && userData['gender'] == 'female') {
        userGender = Gender.female;
      }
    } catch (_) {}

    final prayerTimes = _calculatePrayerTimes(today, lat, lng);
    final cycle = _storageService.getMenstrualCycle();
    final startMoment = cycle?.startDate;

    final generatedEntries = <PrayerEntry>[];
    final entryIds = <String>[];

    for (final type in PrayerType.values) {
      final id = '${dateStr}_${type.name}';
      final scheduledTime = prayerTimes[type] ?? today;
      
      final isBeforeStart = isPeriod && startMoment != null && scheduledTime.isBefore(startMoment);
      final initialStatus = (isPeriod && !isBeforeStart) ? PrayerStatus.exempted : PrayerStatus.notStarted;

      final entry = PrayerEntry(
        id: id,
        date: today,
        prayerType: type,
        status: initialStatus,
        scheduledTime: scheduledTime,
        components: _buildDefaultComponents(type, isFriday: isFriday, gender: userGender),
        isDirty: true,
        updatedAt: DateTime.now(),
      );

      await _entriesBox.put(id, entry);
      generatedEntries.add(entry);
      entryIds.add(id);
    }

    final newLog = DailyPrayerLog(
      date: today,
      prayerEntryIds: entryIds,
      isPeriodMode: isPeriod,
      latitude: lat,
      longitude: lng,
    );

    await _logsBox.put(dateStr, newLog);

    return generatedEntries;
  }

  /// Recomputes today's scheduled times for [lat]/[lng] without touching any
  /// logged state, then records the coordinates on the day's log.
  Future<List<PrayerEntry>> _retimeEntries(
    List<PrayerEntry> entries,
    DailyPrayerLog log,
    String dateStr,
    DateTime today,
    double lat,
    double lng,
  ) async {
    final prayerTimes = _calculatePrayerTimes(today, lat, lng);
    final retimed = <PrayerEntry>[];

    for (final entry in entries) {
      final scheduledTime = prayerTimes[entry.prayerType];
      if (scheduledTime == null) {
        retimed.add(entry);
        continue;
      }
      final updated = entry.copyWith(
        scheduledTime: scheduledTime,
        isDirty: true,
        updatedAt: DateTime.now(),
      );
      await _entriesBox.put(updated.id, updated);
      retimed.add(updated);
    }

    await _logsBox.put(
      dateStr,
      log.copyWith(latitude: lat, longitude: lng),
    );

    return retimed;
  }

  /// True when both stored and incoming coordinates point at the same place.
  /// Rounded to 2 decimals (≈1 km) so GPS jitter does not rewrite the day.
  bool _sameLocation(
    double? storedLat,
    double? storedLng,
    double lat,
    double lng,
  ) {
    if (storedLat == null || storedLng == null) return false;
    return _round(storedLat) == _round(lat) && _round(storedLng) == _round(lng);
  }

  double _round(double value) => (value * 100).roundToDouble() / 100;

  @override
  Future<PrayerEntry?> getPrayerEntry(String id) async {
    return _entriesBox.get(id);
  }

  @override
  Future<void> updatePrayerStatus(
    String id,
    PrayerStatus status, {
    List<PrayerComponentEntry>? components,
    bool? isReminderEnabled,
  }) async {
    final existing = _entriesBox.get(id);
    if (existing == null) return;

    List<PrayerComponentEntry> finalComponents = components ?? existing.components;
    if (components == null && finalComponents.isNotEmpty) {
      final updatedList = <PrayerComponentEntry>[];
      for (final comp in finalComponents) {
        if (!comp.isSunnah) {
          if (status == PrayerStatus.completed || status == PrayerStatus.qadha) {
            updatedList.add(comp.copyWith(completedRakats: comp.totalRakats));
          } else if (status == PrayerStatus.notStarted) {
            updatedList.add(comp.copyWith(completedRakats: 0));
          } else {
            updatedList.add(comp);
          }
        } else {
          updatedList.add(comp);
        }
      }
      finalComponents = updatedList;
    }

    final updated = existing.copyWith(
      status: status,
      completedAt: (status == PrayerStatus.completed || status == PrayerStatus.qadha)
          ? (existing.completedAt ?? DateTime.now())
          : null,
      components: finalComponents,
      isReminderEnabled: isReminderEnabled ?? existing.isReminderEnabled,
      isDirty: true,
      updatedAt: DateTime.now(),
    );

    await _entriesBox.put(id, updated);
  }

  @override
  Future<List<DailyPrayerLog>> getLogsInRange(DateTime start, DateTime end) async {
    final normStart = _normalizeDate(start);
    final normEnd = _normalizeDate(end);

    final logs = <DailyPrayerLog>[];
    for (final key in _logsBox.keys) {
      final log = _logsBox.get(key);
      if (log != null) {
        final normLogDate = _normalizeDate(log.date);
        if (!normLogDate.isBefore(normStart) && !normLogDate.isAfter(normEnd)) {
          logs.add(log);
        }
      }
    }

    logs.sort((a, b) => a.date.compareTo(b.date));
    return logs;
  }

  @override
  Future<StreakResult> getCurrentStreakState() async {
    final logs = _logsBox.values.toList();
    final entriesMap = <String, PrayerEntry>{};

    for (final entry in _entriesBox.values) {
      entriesMap[entry.id] = entry;
    }

    return _calculateStreakUseCase(logs, entriesMap, today: DateTime.now());
  }

  Map<PrayerType, DateTime> _calculatePrayerTimes(
    DateTime date,
    double lat,
    double lng,
  ) {
    final coordinates = Coordinates(lat, lng);
    final params = CalculationMethod.muslim_world_league.getParameters();
    params.madhab = Madhab.shafi;

    final adhanTimes = PrayerTimes(
      coordinates,
      DateComponents.from(date),
      params,
    );

    return {
      PrayerType.fajr: adhanTimes.fajr,
      PrayerType.dhuhr: adhanTimes.dhuhr,
      PrayerType.asr: adhanTimes.asr,
      PrayerType.maghrib: adhanTimes.maghrib,
      PrayerType.isha: adhanTimes.isha,
    };
  }

  List<PrayerComponentEntry> _buildDefaultComponents(PrayerType type, {bool isFriday = false, Gender gender = Gender.male}) {
    if (isFriday && type == PrayerType.dhuhr && gender == Gender.male) {
      return const [
        PrayerComponentEntry(isSunnah: true, totalRakats: 4, completedRakats: 0, performedAlone: true),
        PrayerComponentEntry(isSunnah: false, totalRakats: 2, completedRakats: 0, performedAlone: true), // 2 Fard Jumu'ah (plus Khutbah)
        PrayerComponentEntry(isSunnah: true, totalRakats: 4, completedRakats: 0, performedAlone: true),
        PrayerComponentEntry(isSunnah: true, totalRakats: 2, completedRakats: 0, performedAlone: true),
      ];
    }

    switch (type) {
      case PrayerType.fajr:
        return const [
          PrayerComponentEntry(isSunnah: true, totalRakats: 2, completedRakats: 0, performedAlone: true),
          PrayerComponentEntry(isSunnah: false, totalRakats: 2, completedRakats: 0, performedAlone: true),
        ];
      case PrayerType.dhuhr:
        return const [
          PrayerComponentEntry(isSunnah: true, totalRakats: 4, completedRakats: 0, performedAlone: true),
          PrayerComponentEntry(isSunnah: false, totalRakats: 4, completedRakats: 0, performedAlone: true),
          PrayerComponentEntry(isSunnah: true, totalRakats: 2, completedRakats: 0, performedAlone: true),
          PrayerComponentEntry(isSunnah: true, totalRakats: 2, completedRakats: 0, performedAlone: true), // 2 Nafl
        ];
      case PrayerType.asr:
        return const [
          PrayerComponentEntry(isSunnah: true, totalRakats: 4, completedRakats: 0, performedAlone: true),
          PrayerComponentEntry(isSunnah: false, totalRakats: 4, completedRakats: 0, performedAlone: true),
        ];
      case PrayerType.maghrib:
        return const [
          PrayerComponentEntry(isSunnah: false, totalRakats: 3, completedRakats: 0, performedAlone: true),
          PrayerComponentEntry(isSunnah: true, totalRakats: 2, completedRakats: 0, performedAlone: true),
          PrayerComponentEntry(isSunnah: true, totalRakats: 2, completedRakats: 0, performedAlone: true), // 2 Nafl
        ];
      case PrayerType.isha:
        return const [
          PrayerComponentEntry(isSunnah: true, totalRakats: 4, completedRakats: 0, performedAlone: true), // 4 Sunnat Ghair Muakkadah
          PrayerComponentEntry(isSunnah: false, totalRakats: 4, completedRakats: 0, performedAlone: true),
          PrayerComponentEntry(isSunnah: true, totalRakats: 2, completedRakats: 0, performedAlone: true),
          PrayerComponentEntry(isSunnah: true, totalRakats: 2, completedRakats: 0, performedAlone: true), // 2 Nafl
          PrayerComponentEntry(isSunnah: true, totalRakats: 3, completedRakats: 0, performedAlone: true), // 3 Witr Wajib
          PrayerComponentEntry(isSunnah: true, totalRakats: 2, completedRakats: 0, performedAlone: true), // 2 Nafl
        ];
    }
  }

  DateTime _normalizeDate(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

  String _dateKey(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  String _makeNaflLogKey(String prayerId, String dateKey) => '${prayerId}_$dateKey';

  // ── Nafl Prayers Implementation ──
  @override
  Future<List<NaflPrayerEntity>> getNaflCatalog() async {
    if (_naflCatalogBox.isEmpty) {
      await SalahHiveRegistrar.seedNaflCatalogIfNeeded(
        catalogBoxOverride: _naflCatalogBox,
      );
    }
    final models = _naflCatalogBox.values.toList()
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<NaflPrayerEntity?> getNaflPrayer(String id) async {
    if (_naflCatalogBox.isEmpty) {
      await SalahHiveRegistrar.seedNaflCatalogIfNeeded(
        catalogBoxOverride: _naflCatalogBox,
      );
    }
    return _naflCatalogBox.get(id)?.toEntity();
  }

  @override
  Future<NaflLogEntity?> getNaflLog(String prayerId, String dateKey) async {
    final key = _makeNaflLogKey(prayerId, dateKey);
    return _naflLogsBox.get(key)?.toEntity();
  }

  @override
  Future<Map<String, NaflLogEntity>> getTodayNaflLogs(String dateKey) async {
    final map = <String, NaflLogEntity>{};
    for (final log in _naflLogsBox.values) {
      if (log.dateKey == dateKey) {
        map[log.prayerId] = log.toEntity();
      }
    }
    return map;
  }

  @override
  Future<void> logNaflPrayer({
    required String prayerId,
    required String dateKey,
    required int rakat,
    String? note,
  }) async {
    final key = _makeNaflLogKey(prayerId, dateKey);
    final existing = _naflLogsBox.get(key);
    final logModel = NaflLogModel(
      id: key,
      prayerId: prayerId,
      dateKey: dateKey,
      rakat: rakat,
      note: note,
      createdAt: existing?.createdAt ?? DateTime.now(),
    );
    await _naflLogsBox.put(key, logModel);
  }

  @override
  Future<void> removeNaflLog(String prayerId, String dateKey) async {
    final key = _makeNaflLogKey(prayerId, dateKey);
    await _naflLogsBox.delete(key);
  }

  @override
  Future<NaflUserPrefEntity> getNaflUserPref(String prayerId) async {
    final model = _naflUserPrefBox.get(prayerId);
    return model?.toEntity() ?? NaflUserPrefEntity(prayerId: prayerId);
  }

  @override
  Future<void> toggleNaflFavorite(String prayerId) async {
    final existing = _naflUserPrefBox.get(prayerId);
    final newModel = NaflUserPrefModel(
      prayerId: prayerId,
      isFavorite: !(existing?.isFavorite ?? false),
      weeklyGoal: existing?.weeklyGoal,
    );
    await _naflUserPrefBox.put(prayerId, newModel);
  }

  @override
  Future<void> setNaflWeeklyGoal(String prayerId, int? goalDays) async {
    final existing = _naflUserPrefBox.get(prayerId);
    final newModel = NaflUserPrefModel(
      prayerId: prayerId,
      isFavorite: existing?.isFavorite ?? false,
      weeklyGoal: goalDays,
    );
    await _naflUserPrefBox.put(prayerId, newModel);
  }

  @override
  Future<List<bool>> getNaflWeeklyProgress(
    String prayerId,
    DateTime weekDate,
  ) async {
    final norm = _normalizeDate(weekDate);
    final monday = norm.subtract(Duration(days: norm.weekday - 1));
    final progress = <bool>[];
    for (int i = 0; i < 7; i++) {
      final day = monday.add(Duration(days: i));
      final key = _makeNaflLogKey(prayerId, _dateKey(day));
      progress.add(_naflLogsBox.containsKey(key));
    }
    return progress;
  }
}
