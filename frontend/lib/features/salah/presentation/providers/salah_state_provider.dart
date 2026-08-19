import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/prayer_component_entry.dart';
import '../../data/models/prayer_entry.dart';
import '../../data/models/prayer_status.dart';
import '../../domain/models/streak_result.dart';
import '../../domain/repositories/salah_repository.dart';

class SalahState {
  final List<PrayerEntry> todayPrayers;
  final StreakResult streakResult;
  final bool isLoading;
  final String? errorMessage;

  const SalahState({
    this.todayPrayers = const [],
    this.streakResult = const StreakResult(currentStreak: 0, longestStreak: 0),
    this.isLoading = false,
    this.errorMessage,
  });

  SalahState copyWith({
    List<PrayerEntry>? todayPrayers,
    StreakResult? streakResult,
    bool? isLoading,
    String? errorMessage,
  }) {
    return SalahState(
      todayPrayers: todayPrayers ?? this.todayPrayers,
      streakResult: streakResult ?? this.streakResult,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }
}

class SalahNotifier extends StateNotifier<SalahState> {
  final SalahRepository _repository;

  SalahNotifier(this._repository) : super(const SalahState()) {
    loadTodayData();
  }

  Future<void> loadTodayData({double? latitude, double? longitude}) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final prayers = await _repository.getTodayPrayers(
        latitude: latitude,
        longitude: longitude,
      );
      final streak = await _repository.getCurrentStreakState();
      state = state.copyWith(
        todayPrayers: prayers,
        streakResult: streak,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString(),
      );
    }
  }

  Future<void> updatePrayerStatus(
    String id,
    PrayerStatus status, {
    List<PrayerComponentEntry>? components,
    bool? isReminderEnabled,
  }) async {
    try {
      await _repository.updatePrayerStatus(
        id,
        status,
        components: components,
        isReminderEnabled: isReminderEnabled,
      );
      final updatedPrayers = await _repository.getTodayPrayers();
      final updatedStreak = await _repository.getCurrentStreakState();
      state = state.copyWith(
        todayPrayers: updatedPrayers,
        streakResult: updatedStreak,
      );
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
    }
  }
}
