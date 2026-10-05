import 'package:geolocator/geolocator.dart';

/// Why a location lookup did not produce coordinates.
enum LocationAvailability {
  /// Coordinates are available.
  granted,

  /// Device location services are switched off.
  serviceDisabled,

  /// Permission was refused (may be requested again).
  permissionDenied,

  /// Permission was refused permanently — only OS settings can re-enable it.
  permissionDeniedForever,

  /// Permission is fine but no fix could be obtained.
  unavailable,
}

/// Outcome of a [LocationService.resolve] call.
class LocationResult {
  final LocationAvailability availability;
  final double? latitude;
  final double? longitude;

  const LocationResult({
    required this.availability,
    this.latitude,
    this.longitude,
  });

  bool get hasFix => latitude != null && longitude != null;

  /// True when the user still has a choice to make (re-request or open settings).
  bool get needsUserAction =>
      availability == LocationAvailability.permissionDenied ||
      availability == LocationAvailability.permissionDeniedForever;
}

/// Shared device-location access for the whole app.
///
/// Single implementation of the permission → last-known → current-position flow
/// used by the Qibla compass and by the prayer-time calculation, so no feature
/// duplicates it (rules §3.2). Returns data only — no localisation, no UI.
class LocationService {
  const LocationService();

  /// A cached fix younger than this is good enough for prayer times; older
  /// fixes are treated as "possibly another city" and a live fix is requested.
  static const Duration _lastKnownMaxAge = Duration(hours: 1);

  static const LocationSettings _settings = LocationSettings(
    accuracy: LocationAccuracy.low,
    timeLimit: Duration(seconds: 10),
  );

  /// Resolves the device position.
  ///
  /// Set [requestPermission] to true only from a user-initiated action — a
  /// read-only call must never raise a system permission prompt.
  Future<LocationResult> resolve({bool requestPermission = false}) async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return const LocationResult(
          availability: LocationAvailability.serviceDisabled,
        );
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied && requestPermission) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.deniedForever) {
        return const LocationResult(
          availability: LocationAvailability.permissionDeniedForever,
        );
      }
      if (permission == LocationPermission.denied) {
        return const LocationResult(
          availability: LocationAvailability.permissionDenied,
        );
      }

      final lastKnown = await Geolocator.getLastKnownPosition();
      if (lastKnown != null && _isFresh(lastKnown)) {
        return _fromPosition(lastKnown);
      }

      try {
        final current =
            await Geolocator.getCurrentPosition(locationSettings: _settings);
        return _fromPosition(current);
      } catch (_) {
        if (lastKnown != null) return _fromPosition(lastKnown);
        return const LocationResult(
          availability: LocationAvailability.unavailable,
        );
      }
    } catch (_) {
      return const LocationResult(
        availability: LocationAvailability.unavailable,
      );
    }
  }

  /// Opens the OS settings page so a permanently denied permission can be
  /// re-enabled by the user.
  Future<void> openSettings() => Geolocator.openAppSettings();

  bool _isFresh(Position position) =>
      DateTime.now().difference(position.timestamp) < _lastKnownMaxAge;

  LocationResult _fromPosition(Position position) => LocationResult(
        availability: LocationAvailability.granted,
        latitude: position.latitude,
        longitude: position.longitude,
      );
}
