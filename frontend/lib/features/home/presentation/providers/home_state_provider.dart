import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hijri/hijri_calendar.dart';
import '../../../../app/di/providers.dart';
import '../../../../app/router/route_names.dart';
import '../../../../constants/enums/gender.dart';
import '../../../../core/storage/hive_storage_service.dart';
import '../../../dua/domain/entities/dua_entity.dart';
import '../../../dua/domain/repositories/dua_repository.dart';
import '../../data/models/daily_progress_model.dart';
import '../../data/models/menstrual_cycle_model.dart';

// ---------------------------------------------------------------------------
// Real-date helpers
// ---------------------------------------------------------------------------

String _computeHijriDate() {
  try {
    final hijri = HijriCalendar.now();
    final monthNames = [
      'Muharram', 'Safar', "Rabi' al-Awwal", "Rabi' al-Thani",
      'Jumada al-Awwal', 'Jumada al-Thani', 'Rajab', "Sha'ban",
      'Ramadan', 'Shawwal', "Dhu al-Qi'dah", 'Dhu al-Hijjah',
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
    'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'
  ];
  const months = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December',
  ];
  final dayName = days[(now.weekday - 1) % 7];
  final monthName = months[now.month - 1];
  return '$dayName, ${now.day} $monthName ${now.year}';
}

// ---------------------------------------------------------------------------
// View-model data classes
// ---------------------------------------------------------------------------

class SalahItem {
  final String name;
  final String time;
  final IconData icon;
  final bool isCompleted;

  const SalahItem({
    required this.name,
    required this.time,
    required this.icon,
    this.isCompleted = false,
  });
}

class IbadahItem {
  final String title;
  final IconData icon;
  final int current;
  final int total;
  final String unit;
  final String? displayValue;
  final String? statusText;
  final Color iconColor;
  final String? routePath;

  const IbadahItem({
    required this.title,
    required this.icon,
    this.current = 0,
    this.total = 0,
    this.unit = '',
    this.displayValue,
    this.statusText,
    this.iconColor = const Color(0xFF1B5E20),
    this.routePath,
  });

  double get progress => total > 0 ? (current / total).clamp(0.0, 1.0) : 0.0;
}

// ---------------------------------------------------------------------------
// HomeState
// ---------------------------------------------------------------------------

class HomeState {
  final String greetingSmall;
  final String greetingLarge;
  final String greetingSubtext;
  final String hijriDate;
  final String gregorianDate;

  // Daily progress
  final int completedTasks;
  final int totalTasks;
  final int streakDays;

  // Mode toggles
  final bool isRamadanMode;
  final Gender gender;
  final bool isMenstrualModeActive;
  final DateTime? menstrualStartDate;
  final DateTime? menstrualExpectedEndDate;

  // Salah row
  final List<SalahItem> salahList;

  // Ibadah grid
  final List<IbadahItem> ibadahList;

  // Dua of the Day
  final DuaEntity? duaOfTheDay;
  final bool isLoadingDua;

  const HomeState({
    this.greetingSmall = 'Assalamu Alaikum 🌿',
    this.greetingLarge = 'Alhamdulillah!',
    this.greetingSubtext = "Let's make today better than yesterday.",
    this.hijriDate = '24 Shawwal 1446 AH',
    this.gregorianDate = 'Saturday, 2 May 2025',
    this.completedTasks = 13,
    this.totalTasks = 18,
    this.streakDays = 7,
    this.isRamadanMode = false,
    this.gender = Gender.male,
    this.isMenstrualModeActive = false,
    this.menstrualStartDate,
    this.menstrualExpectedEndDate,
    this.salahList = const [],
    this.ibadahList = const [],
    this.duaOfTheDay,
    this.isLoadingDua = true,
  });

  /// True when ALL 5 salah prayers for today are marked as completed.
  bool get isAllSalahCompleted =>
      salahList.isNotEmpty && salahList.every((s) => s.isCompleted);

  double get progressPercent =>
      totalTasks > 0 ? (completedTasks / totalTasks) : 0.0;

  HomeState copyWith({
    String? greetingSmall,
    String? greetingLarge,
    String? greetingSubtext,
    String? hijriDate,
    String? gregorianDate,
    int? completedTasks,
    int? totalTasks,
    int? streakDays,
    bool? isRamadanMode,
    Gender? gender,
    bool? isMenstrualModeActive,
    DateTime? menstrualStartDate,
    DateTime? menstrualExpectedEndDate,
    List<SalahItem>? salahList,
    List<IbadahItem>? ibadahList,
    DuaEntity? duaOfTheDay,
    bool? isLoadingDua,
  }) {
    return HomeState(
      greetingSmall: greetingSmall ?? this.greetingSmall,
      greetingLarge: greetingLarge ?? this.greetingLarge,
      greetingSubtext: greetingSubtext ?? this.greetingSubtext,
      hijriDate: hijriDate ?? this.hijriDate,
      gregorianDate: gregorianDate ?? this.gregorianDate,
      completedTasks: completedTasks ?? this.completedTasks,
      totalTasks: totalTasks ?? this.totalTasks,
      streakDays: streakDays ?? this.streakDays,
      isRamadanMode: isRamadanMode ?? this.isRamadanMode,
      gender: gender ?? this.gender,
      isMenstrualModeActive:
          isMenstrualModeActive ?? this.isMenstrualModeActive,
      menstrualStartDate: menstrualStartDate ?? this.menstrualStartDate,
      menstrualExpectedEndDate:
          menstrualExpectedEndDate ?? this.menstrualExpectedEndDate,
      salahList: salahList ?? this.salahList,
      ibadahList: ibadahList ?? this.ibadahList,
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

  HomeNotifier(this._duaRepository, this._hiveStorageService)
      : super(const HomeState()) {
    _init();
  }

  Future<void> _init() async {
    // 1. Read Daily Progress from Hive
    final todayKey = DateTime.now().toIso8601String().split('T').first;
    DailyProgressModel? progressModel =
        _hiveStorageService.getDailyProgress(todayKey);

    if (progressModel == null) {
      progressModel = DailyProgressModel(
        date: todayKey,
        completedCount: 13,
        totalCount: 18,
        streakCount: 7,
      );
      await _hiveStorageService.saveDailyProgress(progressModel);
    }

    // 2. Read Menstrual Cycle status from Hive
    final menstrualCycle = _hiveStorageService.getMenstrualCycle();
    final isMenstrualActive = menstrualCycle?.isActive ?? false;

    state = state.copyWith(
      completedTasks: progressModel.completedCount,
      totalTasks: progressModel.totalCount,
      streakDays: progressModel.streakCount,
      isMenstrualModeActive: isMenstrualActive,
      menstrualStartDate: menstrualCycle?.startDate,
      menstrualExpectedEndDate: menstrualCycle?.expectedEndDate,
      hijriDate: _computeHijriDate(),
      gregorianDate: _computeGregorianDate(),
      salahList: _mockSalahList(),
      ibadahList: _mockIbadahList(),
    );

    // 3. Load Dua of the Day
    try {
      final duas = await _duaRepository.getDuas();
      if (duas.isNotEmpty) {
        final dayOfYear = DateTime.now()
            .difference(DateTime(DateTime.now().year, 1, 1))
            .inDays;
        final dua = duas[dayOfYear % duas.length];
        state = state.copyWith(duaOfTheDay: dua, isLoadingDua: false);
      } else {
        state = state.copyWith(isLoadingDua: false);
      }
    } catch (e) {
      state = state.copyWith(isLoadingDua: false);
      debugPrint('Failed to load Dua of the Day: $e');
    }
  }

  /// Toggle Ramadan Mode
  void toggleRamadanMode(bool isRamadan) {
    if (isRamadan) {
      state = state.copyWith(
        isRamadanMode: true,
        greetingSmall: 'Assalamu Alaikum 🌿',
        greetingLarge: 'Ramadan Mubarak! 🌙',
        greetingSubtext:
            'May this Ramadan bring you\nbarakah, peace and endless rewards. 💚',
        hijriDate: _computeHijriDate(),
        gregorianDate: _computeGregorianDate(),
        completedTasks: 15,
        totalTasks: 18,
        streakDays: 12,
        salahList: _mockRamadanSalahList(),
        ibadahList: _mockRamadanIbadahList(),
      );
    } else {
      final todayKey = DateTime.now().toIso8601String().split('T').first;
      final progressModel = _hiveStorageService.getDailyProgress(todayKey);

      state = state.copyWith(
        isRamadanMode: false,
        greetingSmall: 'Assalamu Alaikum 🌿',
        greetingLarge: 'Alhamdulillah!',
        greetingSubtext: "Let's make today better than yesterday.",
        hijriDate: _computeHijriDate(),
        gregorianDate: _computeGregorianDate(),
        completedTasks: progressModel?.completedCount ?? 13,
        totalTasks: progressModel?.totalCount ?? 18,
        streakDays: progressModel?.streakCount ?? 7,
        salahList: _mockSalahList(),
        ibadahList: _mockIbadahList(),
      );
    }
  }

  /// Set Gender
  void setGender(Gender gender) {
    if (gender == Gender.male && state.isMenstrualModeActive) {
      toggleMenstrualMode(false);
    }
    state = state.copyWith(gender: gender);
  }

  /// Toggle Menstrual Mode
  void toggleMenstrualMode(bool isActive) {
    final currentCycle = _hiveStorageService.getMenstrualCycle();

    if (isActive) {
      final now = DateTime.now();
      final expectedEnd = now.add(const Duration(days: 7));
      final newCycle = MenstrualCycleModel(
        startDate: now,
        expectedEndDate: expectedEnd,
        isActive: true,
        history: currentCycle?.history ?? [],
      );

      _hiveStorageService.saveMenstrualCycle(newCycle);

      state = state.copyWith(
        isMenstrualModeActive: true,
        menstrualStartDate: now,
        menstrualExpectedEndDate: expectedEnd,
      );
    } else {
      final history = List<MenstrualCycleEntry>.from(currentCycle?.history ?? []);
      if (currentCycle?.startDate != null) {
        history.add(MenstrualCycleEntry(
          startDate: currentCycle!.startDate!,
          endDate: DateTime.now(),
        ));
      }

      final updatedCycle = MenstrualCycleModel(
        startDate: null,
        expectedEndDate: null,
        isActive: false,
        history: history,
      );

      _hiveStorageService.saveMenstrualCycle(updatedCycle);

      state = state.copyWith(
        isMenstrualModeActive: false,
        menstrualStartDate: null,
        menstrualExpectedEndDate: null,
      );
    }
  }

  /// Helper to end menstrual mode
  void endMenstrualMode() => toggleMenstrualMode(false);

  List<SalahItem> _mockSalahList() => const [
        SalahItem(
          name: 'Fajr',
          time: '04:35 AM',
          icon: Icons.nightlight_round,
          isCompleted: true,
        ),
        SalahItem(
          name: 'Dhuhr',
          time: '12:21 PM',
          icon: Icons.wb_sunny_rounded,
          isCompleted: true,
        ),
        SalahItem(
          name: 'Asr',
          time: '03:45 PM',
          icon: Icons.wb_sunny_outlined,
          isCompleted: true,
        ),
        SalahItem(
          name: 'Maghrib',
          time: '06:58 PM',
          icon: Icons.wb_twilight_rounded,
          isCompleted: true,
        ),
        SalahItem(
          name: 'Isha',
          time: '08:15 PM',
          icon: Icons.nightlight_outlined,
          isCompleted: false,
        ),
      ];

  List<SalahItem> _mockRamadanSalahList() => const [
        SalahItem(
          name: 'Fajr',
          time: '04:32 AM',
          icon: Icons.nightlight_round,
          isCompleted: true,
        ),
        SalahItem(
          name: 'Dhuhr',
          time: '12:18 PM',
          icon: Icons.wb_sunny_rounded,
          isCompleted: true,
        ),
        SalahItem(
          name: 'Asr',
          time: '03:42 PM',
          icon: Icons.wb_sunny_outlined,
          isCompleted: true,
        ),
        SalahItem(
          name: 'Maghrib',
          time: '06:48 PM',
          icon: Icons.wb_twilight_rounded,
          isCompleted: true,
        ),
        SalahItem(
          name: 'Isha',
          time: '08:05 PM',
          icon: Icons.nightlight_outlined,
          isCompleted: true,
        ),
      ];

  List<IbadahItem> _mockIbadahList() => const [
        IbadahItem(
          title: "Qur'an Recitation",
          icon: Icons.menu_book_rounded,
          current: 12,
          total: 20,
          unit: 'Pages',
          iconColor: Color(0xFF2E7D32),
          routePath: RouteNames.quranPath,
        ),
        IbadahItem(
          title: 'Zikr Counter',
          icon: Icons.auto_awesome,
          current: 450,
          total: 1000,
          unit: '',
          iconColor: Color(0xFF1565C0),
          routePath: RouteNames.zikrPath,
        ),
        IbadahItem(
          title: 'Nawafil Prayers',
          icon: Icons.person_pin_rounded,
          current: 2,
          total: 4,
          unit: '',
          statusText: 'Completed',
          iconColor: Color(0xFF6A1B9A),
          routePath: RouteNames.nawafilPath,
        ),
        IbadahItem(
          title: 'Daily Habits',
          icon: Icons.checklist_rounded,
          current: 3,
          total: 6,
          unit: '',
          statusText: 'Completed',
          iconColor: Color(0xFFE65100),
          routePath: RouteNames.dailyHabitsPath,
        ),
        IbadahItem(
          title: 'Self Reflection',
          icon: Icons.self_improvement_rounded,
          current: 4,
          total: 5,
          unit: '',
          statusText: 'Completed',
          iconColor: Color(0xFF00695C),
          routePath: RouteNames.selfReflectionPath,
        ),
        IbadahItem(
          title: 'Fasting',
          icon: Icons.restaurant_rounded,
          current: 0,
          total: 0,
          unit: '',
          displayValue: 'Yes',
          statusText: 'Alhamdulillah',
          iconColor: Color(0xFFAD1457),
          routePath: RouteNames.fastingPath,
        ),
      ];

  List<IbadahItem> _mockRamadanIbadahList() => const [
        IbadahItem(
          title: "Qur'an Recitation",
          icon: Icons.menu_book_rounded,
          current: 12,
          total: 20,
          unit: 'Pages',
          iconColor: Color(0xFF2E7D32),
          routePath: RouteNames.quranPath,
        ),
        IbadahItem(
          title: 'Zikr Counter',
          icon: Icons.auto_awesome,
          current: 670,
          total: 1000,
          unit: '',
          iconColor: Color(0xFF1565C0),
          routePath: RouteNames.zikrPath,
        ),
        IbadahItem(
          title: 'Nawafil Prayers',
          icon: Icons.person_pin_rounded,
          current: 3,
          total: 4,
          unit: '',
          statusText: 'Completed',
          iconColor: Color(0xFF6A1B9A),
          routePath: RouteNames.nawafilPath,
        ),
        IbadahItem(
          title: 'Daily Habits',
          icon: Icons.checklist_rounded,
          current: 4,
          total: 6,
          unit: '',
          statusText: 'Completed',
          iconColor: Color(0xFFE65100),
          routePath: RouteNames.dailyHabitsPath,
        ),
        IbadahItem(
          title: 'Self Reflection',
          icon: Icons.self_improvement_rounded,
          current: 4,
          total: 5,
          unit: '',
          statusText: 'Completed',
          iconColor: Color(0xFF00695C),
          routePath: RouteNames.selfReflectionPath,
        ),
        IbadahItem(
          title: 'Fasting',
          icon: Icons.restaurant_rounded,
          current: 0,
          total: 0,
          unit: '',
          displayValue: 'Yes',
          statusText: 'Alhamdulillah',
          iconColor: Color(0xFFAD1457),
          routePath: RouteNames.fastingPath,
        ),
      ];
}

// ---------------------------------------------------------------------------
// Riverpod providers
// ---------------------------------------------------------------------------

final homeStateProvider =
    StateNotifierProvider<HomeNotifier, HomeState>((ref) {
  final duaRepo = ref.watch(duaRepositoryProvider);
  final hiveStorageService = ref.watch(hiveStorageServiceProvider);
  return HomeNotifier(duaRepo, hiveStorageService);
});
