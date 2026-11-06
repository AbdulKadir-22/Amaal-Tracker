import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hijri/hijri_calendar.dart';
import '../../../../app/di/providers.dart';
import '../../../../constants/enums/gender.dart';
import '../../../auth/presentation/providers/auth_state_provider.dart';
import '../../../../core/storage/hive_storage_service.dart';
import '../../../dua/domain/entities/dua_entity.dart';
import '../../../dua/domain/repositories/dua_repository.dart';
import '../../../salah/domain/repositories/salah_repository.dart';
import '../../data/models/menstrual_cycle_model.dart';

// ---------------------------------------------------------------------------
// Real-date helpers
// ---------------------------------------------------------------------------

String _computeHijriDate() {
  try {
    final hijri = HijriCalendar.now();
    final monthNames = [
      'Muharram',
      'Safar',
      "Rabi' al-Awwal",
      "Rabi' al-Thani",
      'Jumada al-Awwal',
      'Jumada al-Thani',
      'Rajab',
      "Sha'ban",
      'Ramadan',
      'Shawwal',
      "Dhu al-Qi'dah",
      'Dhu al-Hijjah',
    ];
    final month = hijri.hMonth >= 1 && hijri.hMonth <= 12
        ? monthNames[hijri.hMonth - 1]
        : 'Month';
    return '${hijri.hDay} $month ${hijri.hYear} AH';
  } catch (_) {
    return 'Islamic Date';
  }
}

String _computeGregorianDate() {
  final now = DateTime.now();
  const days = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];
  const months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];
  final dayName = days[(now.weekday - 1) % 7];
  final monthName = months[now.month - 1];
  return '$dayName, ${now.day} $monthName ${now.year}';
}

// ---------------------------------------------------------------------------
// HomeState
// ---------------------------------------------------------------------------

class HomeState {
  final String hijriDate;
  final String gregorianDate;

  // Mode toggles
  final bool isRamadanMode;
  final Gender gender;
  final bool isMenstrualModeActive;
  final DateTime? menstrualStartDate;
  final DateTime? menstrualExpectedEndDate;

  // Dua of the Day
  final DuaEntity? duaOfTheDay;
  final bool isLoadingDua;

  const HomeState({
    this.hijriDate = '',
    this.gregorianDate = '',
    this.isRamadanMode = false,
    this.gender = Gender.male,
    this.isMenstrualModeActive = false,
    this.menstrualStartDate,
    this.menstrualExpectedEndDate,
    this.duaOfTheDay,
    this.isLoadingDua = true,
  });

  HomeState copyWith({
    String? hijriDate,
    String? gregorianDate,
    bool? isRamadanMode,
    Gender? gender,
    bool? isMenstrualModeActive,
    DateTime? menstrualStartDate,
    DateTime? menstrualExpectedEndDate,
    bool clearMenstrualDates = false,
    DuaEntity? duaOfTheDay,
    bool? isLoadingDua,
  }) {
    return HomeState(
      hijriDate: hijriDate ?? this.hijriDate,
      gregorianDate: gregorianDate ?? this.gregorianDate,
      isRamadanMode: isRamadanMode ?? this.isRamadanMode,
      gender: gender ?? this.gender,
      isMenstrualModeActive:
          isMenstrualModeActive ?? this.isMenstrualModeActive,
      menstrualStartDate: clearMenstrualDates
          ? null
          : (menstrualStartDate ?? this.menstrualStartDate),
      menstrualExpectedEndDate: clearMenstrualDates
          ? null
          : (menstrualExpectedEndDate ?? this.menstrualExpectedEndDate),
      duaOfTheDay: duaOfTheDay ?? this.duaOfTheDay,
      isLoadingDua: isLoadingDua ?? this.isLoadingDua,
    );
  }
}

// ---------------------------------------------------------------------------
// HomeNotifier
// ---------------------------------------------------------------------------

class HomeNotifier extends StateNotifier<HomeState> {
  final DuaRepository _duaRepository;
  final HiveStorageService _hiveStorageService;
  final SalahRepository _salahRepository;

  HomeNotifier(
    this._duaRepository,
    this._hiveStorageService,
    this._salahRepository,
  ) : super(const HomeState()) {
    refreshForNewDay();
  }

  /// Rebuilds everything that is scoped to the calendar day: the Hijri and
  /// Gregorian headings, the menstrual status (a cycle that ran past its
  /// expected end expires here) and the dua of the day.
  ///
  /// Called on construction and again when the clock passes 12 AM. The state is
  /// rebuilt rather than copied field-by-field so an expired cycle can actually
  /// clear its dates, which [HomeState.copyWith] cannot express.
  Future<void> refreshForNewDay() async {
    final cycle = _hiveStorageService.getMenstrualCycle();
    final isMenstrualActive = await _salahRepository.isTodayPeriodMode();
    if (!mounted) return;

    if (isMenstrualActive && cycle != null) {
      final now = DateTime.now();
      final todayNorm = DateTime(now.year, now.month, now.day);
      final activeDates = List<DateTime>.from(cycle.activeDates);
      if (!activeDates.any((d) =>
          d.year == todayNorm.year &&
          d.month == todayNorm.month &&
          d.day == todayNorm.day)) {
        activeDates.add(todayNorm);
        final updatedCycle = cycle.copyWith(activeDates: activeDates);
        _hiveStorageService.saveMenstrualCycle(updatedCycle);
      }
    }

    state = HomeState(
      hijriDate: _computeHijriDate(),
      gregorianDate: _computeGregorianDate(),
      isRamadanMode: state.isRamadanMode,
      gender: state.gender,
      isMenstrualModeActive: isMenstrualActive,
      menstrualStartDate: isMenstrualActive ? cycle?.startDate : null,
      menstrualExpectedEndDate: isMenstrualActive
          ? cycle?.expectedEndDate
          : null,
    );

    await _loadDuaOfTheDay();
  }

  Future<void> _loadDuaOfTheDay() async {
    try {
      final duas = await _duaRepository.getDuas();
      if (!mounted) return;
      if (duas.isEmpty) {
        state = state.copyWith(isLoadingDua: false);
        return;
      }
      final dayOfYear = DateTime.now()
          .difference(DateTime(DateTime.now().year, 1, 1))
          .inDays;
      final dua = duas[dayOfYear % duas.length];
      state = state.copyWith(duaOfTheDay: dua, isLoadingDua: false);
    } catch (e) {
      if (!mounted) return;
      state = state.copyWith(isLoadingDua: false);
      debugPrint('Failed to load Dua of the Day: $e');
    }
  }

  /// Toggle Ramadan Mode
  void toggleRamadanMode(bool isRamadan) {
    state = state.copyWith(isRamadanMode: isRamadan);
  }

  void syncGender(Gender? gender) {
    if (gender == null) return;
    if (gender == Gender.male && state.isMenstrualModeActive) {
      toggleMenstrualMode(false);
    }
    state = state.copyWith(gender: gender);
  }

  /// Toggle Menstrual Mode
  void toggleMenstrualMode(bool isActive) {
    if (state.gender != Gender.female) {
      return; // Only female users can access menstrual mode
    }

    final currentCycle = _hiveStorageService.getMenstrualCycle();

    if (isActive) {
      final now = DateTime.now();
      final expectedEnd = now.add(const Duration(days: 7));
      final activeDates = List<DateTime>.from(currentCycle?.activeDates ?? []);
      final todayNorm = DateTime(now.year, now.month, now.day);
      if (!activeDates.any((d) =>
          d.year == todayNorm.year &&
          d.month == todayNorm.month &&
          d.day == todayNorm.day)) {
        activeDates.add(todayNorm);
      }
      final newCycle = MenstrualCycleModel(
        startDate: now,
        expectedEndDate: expectedEnd,
        isActive: true,
        history: currentCycle?.history ?? [],
        activeDates: activeDates,
      );

      _hiveStorageService.saveMenstrualCycle(newCycle);

      state = state.copyWith(
        isMenstrualModeActive: true,
        menstrualStartDate: now,
        menstrualExpectedEndDate: expectedEnd,
      );
      _salahRepository.getTodayPrayers();
    } else {
      final history = List<MenstrualCycleEntry>.from(
        currentCycle?.history ?? [],
      );
      final activeDates = List<DateTime>.from(currentCycle?.activeDates ?? []);
      if (currentCycle?.startDate != null) {
        history.add(
          MenstrualCycleEntry(
            startDate: currentCycle!.startDate!,
            endDate: DateTime.now(),
          ),
        );
      }

      final updatedCycle = MenstrualCycleModel(
        startDate: null,
        expectedEndDate: null,
        isActive: false,
        history: history,
        activeDates: activeDates,
      );

      _hiveStorageService.saveMenstrualCycle(updatedCycle);

      state = state.copyWith(
        isMenstrualModeActive: false,
        clearMenstrualDates: true,
      );
      _salahRepository.getTodayPrayers();
    }
  }

  /// Helper to end menstrual mode
  void endMenstrualMode() => toggleMenstrualMode(false);
}

// ---------------------------------------------------------------------------
// Riverpod providers
// ---------------------------------------------------------------------------

final homeStateProvider = StateNotifierProvider<HomeNotifier, HomeState>((ref) {
  final notifier = HomeNotifier(
    ref.watch(duaRepositoryProvider),
    ref.watch(hiveStorageServiceProvider),
    ref.watch(salahRepositoryProvider),
  );

  // Synchronously set initial gender from current auth state
  final currentAuth = ref.read(authStateNotifierProvider);
  if (currentAuth is AuthAuthenticated) {
    notifier.syncGender(currentAuth.user.gender);
  } else if (currentAuth is AuthGuest) {
    notifier.syncGender(currentAuth.gender);
  }

  // Listen to Auth state to automatically sync Gender on subsequent changes
  ref.listen(authStateNotifierProvider, (previous, current) {
    if (current is AuthAuthenticated) {
      notifier.syncGender(current.user.gender);
    } else if (current is AuthGuest) {
      notifier.syncGender(current.gender);
    }
  });

  // Refresh the day-scoped content when the clock passes midnight. Listening
  // (rather than watching) keeps the notifier — and with it the user's Ramadan
  // and gender selections — alive across the rollover.
  ref.listen(dayRolloverProvider, (_, _) => notifier.refreshForNewDay());
  return notifier;
});
