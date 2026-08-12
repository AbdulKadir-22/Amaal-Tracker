import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/dua_local_datasource.dart';
import '../../domain/entities/dua_entity.dart';

// ---------------------------------------------------------------------------
// View-model data classes (not domain entities — these are UI-layer models
// holding mock data for Phase 1; Phase 2 will derive them from Hive storage).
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
  final String? displayValue; // e.g. "Yes" for Fasting — shown as large text instead of current/total
  final String? statusText;   // e.g. "Completed", "Alhamdulillah" — shown as small subtitle
  final Color iconColor;

  const IbadahItem({
    required this.title,
    required this.icon,
    this.current = 0,
    this.total = 0,
    this.unit = '',
    this.displayValue,
    this.statusText,
    this.iconColor = const Color(0xFF1B5E20),
  });

  /// Returns progress as a 0.0–1.0 fraction for linear indicators.
  double get progress => total > 0 ? (current / total).clamp(0.0, 1.0) : 0.0;
}

// ---------------------------------------------------------------------------
// HomeState — single state object consumed by all Home widgets.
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
    this.greetingSubtext = "Let's make today better\nthan yesterday.",
    this.hijriDate = '24 Shawwal 1446 AH',
    this.gregorianDate = 'Saturday, 2 May 2025',
    this.completedTasks = 13,
    this.totalTasks = 18,
    this.streakDays = 7,
    this.salahList = const [],
    this.ibadahList = const [],
    this.duaOfTheDay,
    this.isLoadingDua = true,
  });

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
      salahList: salahList ?? this.salahList,
      ibadahList: ibadahList ?? this.ibadahList,
      duaOfTheDay: duaOfTheDay ?? this.duaOfTheDay,
      isLoadingDua: isLoadingDua ?? this.isLoadingDua,
    );
  }
}

// ---------------------------------------------------------------------------
// HomeNotifier — initialises mock data + loads dua from JSON datasource.
// ---------------------------------------------------------------------------

class HomeNotifier extends StateNotifier<HomeState> {
  final DuaLocalDatasource _duaDatasource;

  HomeNotifier(this._duaDatasource) : super(const HomeState()) {
    _init();
  }

  Future<void> _init() async {
    // Set mock salah + ibadah data
    state = state.copyWith(
      salahList: _mockSalahList(),
      ibadahList: _mockIbadahList(),
    );

    // Load dua from JSON asset
    try {
      final dua = await _duaDatasource.getDuaOfTheDay();
      state = state.copyWith(duaOfTheDay: dua, isLoadingDua: false);
    } catch (e) {
      state = state.copyWith(isLoadingDua: false);
      debugPrint('Failed to load Dua of the Day: $e');
    }
  }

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

  List<IbadahItem> _mockIbadahList() => const [
        IbadahItem(
          title: "Qur'an Recitation",
          icon: Icons.menu_book_rounded,
          current: 12,
          total: 20,
          unit: 'Pages',
          iconColor: Color(0xFF2E7D32),
        ),
        IbadahItem(
          title: 'Zikr Counter',
          icon: Icons.auto_awesome,
          current: 450,
          total: 1000,
          unit: '',
          iconColor: Color(0xFF1565C0),
        ),
        IbadahItem(
          title: 'Nawafil Prayers',
          icon: Icons.person_pin_rounded,
          current: 2,
          total: 4,
          unit: '',
          statusText: 'Completed',
          iconColor: Color(0xFF6A1B9A),
        ),
        IbadahItem(
          title: 'Daily Habits',
          icon: Icons.checklist_rounded,
          current: 3,
          total: 6,
          unit: '',
          statusText: 'Completed',
          iconColor: Color(0xFFE65100),
        ),
        IbadahItem(
          title: 'Self Reflection',
          icon: Icons.self_improvement_rounded,
          current: 4,
          total: 5,
          unit: '',
          statusText: 'Completed',
          iconColor: Color(0xFF00695C),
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
        ),
      ];
}

// ---------------------------------------------------------------------------
// Riverpod providers
// ---------------------------------------------------------------------------

final duaLocalDatasourceProvider = Provider<DuaLocalDatasource>((ref) {
  return DuaLocalDatasource();
});

final homeStateProvider =
    StateNotifierProvider<HomeNotifier, HomeState>((ref) {
  final duaDatasource = ref.watch(duaLocalDatasourceProvider);
  return HomeNotifier(duaDatasource);
});
