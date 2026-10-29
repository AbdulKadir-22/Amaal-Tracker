import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/di/providers.dart';
import '../../domain/entities/nafl_log_entity.dart';
import '../../domain/entities/nafl_prayer_entity.dart';
import '../../domain/entities/nafl_user_pref_entity.dart';
import '../../domain/repositories/salah_repository.dart';

String _todayDateKey(DateTime dt) {
  final y = dt.year.toString().padLeft(4, '0');
  final m = dt.month.toString().padLeft(2, '0');
  final d = dt.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

// ── Catalog State & Notifier ──
class NaflCatalogState {
  final List<NaflPrayerEntity> prayers;
  final bool isLoading;
  final String? errorMessage;

  const NaflCatalogState({
    this.prayers = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  NaflCatalogState copyWith({
    List<NaflPrayerEntity>? prayers,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return NaflCatalogState(
      prayers: prayers ?? this.prayers,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class NaflCatalogNotifier extends StateNotifier<NaflCatalogState> {
  final SalahRepository _repository;

  NaflCatalogNotifier(this._repository) : super(const NaflCatalogState()) {
    loadCatalog();
  }

  Future<void> loadCatalog() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final catalog = await _repository.getNaflCatalog();
      state = state.copyWith(prayers: catalog, isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to load Nafl catalog: $e',
      );
    }
  }
}

// ── Today's Logs State & Notifier ──
class NaflTodayLogsState {
  final Map<String, NaflLogEntity> logs;
  final bool isLoading;
  final String? errorMessage;

  const NaflTodayLogsState({
    this.logs = const {},
    this.isLoading = false,
    this.errorMessage,
  });

  bool isCompletedToday(String prayerId) => logs.containsKey(prayerId);

  NaflTodayLogsState copyWith({
    Map<String, NaflLogEntity>? logs,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return NaflTodayLogsState(
      logs: logs ?? this.logs,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class NaflTodayLogsNotifier extends StateNotifier<NaflTodayLogsState> {
  final SalahRepository _repository;
  final DateTime Function() _clock;

  NaflTodayLogsNotifier(
    this._repository, {
    DateTime Function() clock = DateTime.now,
  })  : _clock = clock,
        super(const NaflTodayLogsState()) {
    loadTodayLogs();
  }

  Future<void> loadTodayLogs() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final dateKey = _todayDateKey(_clock());
      final logsMap = await _repository.getTodayNaflLogs(dateKey);
      state = state.copyWith(logs: logsMap, isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to load today\'s Nafl logs: $e',
      );
    }
  }
}

// ── Detail State & Notifier (Family by prayerId) ──
class NaflPrayerDetailState {
  final NaflPrayerEntity? prayer;
  final NaflLogEntity? todayLog;
  final NaflUserPrefEntity userPref;
  final List<bool> weeklyProgress;
  final bool isLoading;
  final String? errorMessage;

  const NaflPrayerDetailState({
    this.prayer,
    this.todayLog,
    required this.userPref,
    this.weeklyProgress = const [false, false, false, false, false, false, false],
    this.isLoading = false,
    this.errorMessage,
  });

  bool get isCompletedToday => todayLog != null;

  NaflPrayerDetailState copyWith({
    NaflPrayerEntity? prayer,
    NaflLogEntity? todayLog,
    bool clearTodayLog = false,
    NaflUserPrefEntity? userPref,
    List<bool>? weeklyProgress,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return NaflPrayerDetailState(
      prayer: prayer ?? this.prayer,
      todayLog: clearTodayLog ? null : (todayLog ?? this.todayLog),
      userPref: userPref ?? this.userPref,
      weeklyProgress: weeklyProgress ?? this.weeklyProgress,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class NaflPrayerDetailNotifier extends StateNotifier<NaflPrayerDetailState> {
  final SalahRepository _repository;
  final String _prayerId;
  final DateTime Function() _clock;

  NaflPrayerDetailNotifier(
    this._repository,
    this._prayerId, {
    DateTime Function() clock = DateTime.now,
  })  : _clock = clock,
        super(NaflPrayerDetailState(
          userPref: NaflUserPrefEntity(prayerId: _prayerId),
        )) {
    loadDetail();
  }

  Future<void> loadDetail() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final now = _clock();
      final dateKey = _todayDateKey(now);

      final prayer = await _repository.getNaflPrayer(_prayerId);
      final todayLog = await _repository.getNaflLog(_prayerId, dateKey);
      final userPref = await _repository.getNaflUserPref(_prayerId);
      final weeklyProgress = await _repository.getNaflWeeklyProgress(_prayerId, now);

      state = state.copyWith(
        prayer: prayer,
        todayLog: todayLog,
        clearTodayLog: todayLog == null,
        userPref: userPref,
        weeklyProgress: weeklyProgress,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to load details: $e',
      );
    }
  }
}

// ── Actions Provider ──
class NaflActionNotifier {
  final Ref _ref;
  final SalahRepository _repository;

  NaflActionNotifier(this._ref, this._repository);

  Future<void> logPrayer({
    required String prayerId,
    required int rakat,
    String? note,
  }) async {
    final now = DateTime.now();
    final dateKey = _todayDateKey(now);

    await _repository.logNaflPrayer(
      prayerId: prayerId,
      dateKey: dateKey,
      rakat: rakat,
      note: note,
    );

    // Refresh today's logs and detail view
    await _ref.read(naflTodayLogsProvider.notifier).loadTodayLogs();
    await _ref.read(naflPrayerDetailProvider(prayerId).notifier).loadDetail();
  }

  Future<void> removeLog(String prayerId) async {
    final now = DateTime.now();
    final dateKey = _todayDateKey(now);

    await _repository.removeNaflLog(prayerId, dateKey);

    // Refresh today's logs and detail view
    await _ref.read(naflTodayLogsProvider.notifier).loadTodayLogs();
    await _ref.read(naflPrayerDetailProvider(prayerId).notifier).loadDetail();
  }

  Future<void> toggleFavorite(String prayerId) async {
    await _repository.toggleNaflFavorite(prayerId);
    await _ref.read(naflPrayerDetailProvider(prayerId).notifier).loadDetail();
  }

  Future<void> setWeeklyGoal(String prayerId, int? goalDays) async {
    await _repository.setNaflWeeklyGoal(prayerId, goalDays);
    await _ref.read(naflPrayerDetailProvider(prayerId).notifier).loadDetail();
  }
}

// ── Provider Registrations ──

final naflCatalogProvider =
    StateNotifierProvider<NaflCatalogNotifier, NaflCatalogState>((ref) {
  final repo = ref.watch(salahRepositoryProvider);
  return NaflCatalogNotifier(repo);
});

final naflTodayLogsProvider =
    StateNotifierProvider<NaflTodayLogsNotifier, NaflTodayLogsState>((ref) {
  // Watch day rollover to refresh when midnight strikes
  ref.watch(dayRolloverProvider);
  final repo = ref.watch(salahRepositoryProvider);
  return NaflTodayLogsNotifier(repo);
});

final naflPrayerDetailProvider = StateNotifierProvider.family<
    NaflPrayerDetailNotifier, NaflPrayerDetailState, String>((ref, prayerId) {
  // Watch day rollover so weekly progress & today's status adapt across midnight
  ref.watch(dayRolloverProvider);
  final repo = ref.watch(salahRepositoryProvider);
  return NaflPrayerDetailNotifier(repo, prayerId);
});

final naflActionProvider = Provider<NaflActionNotifier>((ref) {
  final repo = ref.watch(salahRepositoryProvider);
  return NaflActionNotifier(ref, repo);
});
