import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/location/location_service.dart';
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

  /// False when the device position could not be resolved and the times fall
  /// back to the Kaaba. The UI shows a "turn on location" notice in that case.
  final bool hasLocation;

  const SalahState({
    this.todayPrayers = const [],
    this.streakResult = const StreakResult(currentStreak: 0, longestStreak: 0),
    this.isLoading = false,
    this.errorMessage,
    this.hasLocation = true,
  });

  SalahState copyWith({
    List<PrayerEntry>? todayPrayers,
    StreakResult? streakResult,
    bool? isLoading,
    String? errorMessage,
    bool? hasLocation,
  }) {
    return SalahState(
      todayPrayers: todayPrayers ?? this.todayPrayers,
      streakResult: streakResult ?? this.streakResult,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      hasLocation: hasLocation ?? this.hasLocation,
    );
  }
}

class SalahNotifier extends StateNotifier<SalahState> {
  final SalahRepository _repository;
  final LocationService _locationService;

  SalahNotifier(this._repository, this._locationService)
      : super(const SalahState()) {
    loadTodayData();
  }

  /// Loads today's prayers and streak.
  ///
  /// Coordinates are resolved from the device when not supplied, so the times
  /// are computed for where the user actually is (falling back to the Kaaba,
  /// with [SalahState.hasLocation] false, when location is unavailable).
  Future<void> loadTodayData({double? latitude, double? longitude}) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      var lat = latitude;
      var lng = longitude;
      var hasLocation = true;

      if (lat == null || lng == null) {
        final result = await _locationService.resolve();
        if (!mounted) return;
        if (result.hasFix) {
          lat = result.latitude;
          lng = result.longitude;
        } else {
          hasLocation = false;
        }
      }

      final prayers = await _repository.getTodayPrayers(
        latitude: lat,
        longitude: lng,
      );
      if (!mounted) return;
      final streak = await _repository.getCurrentStreakState();
      if (!mounted) return;

      state = state.copyWith(
        todayPrayers: prayers,
        streakResult: streak,
        isLoading: false,
        hasLocation: hasLocation,
      );
    } catch (e) {
      if (!mounted) return;
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString(),
      );
    }
  }

  /// Re-requests the device position after the user enables location or grants
  /// the permission.
  Future<void> retryLocation() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final result = await _locationService.resolve(requestPermission: true);
      if (!mounted) return;

      state = state.copyWith(isLoading: false, hasLocation: result.hasFix);
      if (result.hasFix) {
        await loadTodayData(
          latitude: result.latitude,
          longitude: result.longitude,
        );
      }
    } catch (e) {
      if (!mounted) return;
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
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
      if (!mounted) return;
      final updatedStreak = await _repository.getCurrentStreakState();
      if (!mounted) return;
      state = state.copyWith(
        todayPrayers: updatedPrayers,
        streakResult: updatedStreak,
      );
    } catch (e) {
      if (!mounted) return;
      state = state.copyWith(errorMessage: e.toString());
    }
  }
}
