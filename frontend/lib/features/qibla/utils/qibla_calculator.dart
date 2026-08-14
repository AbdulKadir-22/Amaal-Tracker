import 'dart:math';
import '../../../constants/app_constants.dart';

/// Pure utility class for Qibla calculation using spherical trigonometry.
abstract class QiblaCalculator {
  /// Calculates the Qibla bearing in degrees (0° - 360° clockwise from North)
  /// for a given user latitude and longitude.
  static double calculateQiblaBearing(double userLat, double userLng) {
    const kaabaLat = AppConstants.kaabaLatitude;
    const kaabaLng = AppConstants.kaabaLongitude;

    final dLng = _degreesToRadians(kaabaLng - userLng);
    final phi1 = _degreesToRadians(userLat);
    final phi2 = _degreesToRadians(kaabaLat);

    final y = sin(dLng) * cos(phi2);
    final x = cos(phi1) * sin(phi2) - sin(phi1) * cos(phi2) * cos(dLng);

    final bearingRad = atan2(y, x);
    final bearingDeg = (_radiansToDegrees(bearingRad) + 360.0) % 360.0;

    return bearingDeg;
  }

  /// Converts a bearing angle in degrees to cardinal/intercardinal direction text.
  static String getDirectionLabel(double bearing) {
    final normalized = (bearing % 360.0 + 360.0) % 360.0;

    if (normalized >= 337.5 || normalized < 22.5) {
      return 'North';
    } else if (normalized >= 22.5 && normalized < 67.5) {
      return 'North East';
    } else if (normalized >= 67.5 && normalized < 112.5) {
      return 'East';
    } else if (normalized >= 112.5 && normalized < 157.5) {
      return 'South East';
    } else if (normalized >= 157.5 && normalized < 202.5) {
      return 'South';
    } else if (normalized >= 202.5 && normalized < 247.5) {
      return 'South West';
    } else if (normalized >= 247.5 && normalized < 292.5) {
      return 'West';
    } else {
      return 'North West';
    }
  }

  static double _degreesToRadians(double degrees) => degrees * (pi / 180.0);
  static double _radiansToDegrees(double radians) => radians * (180.0 / pi);
}
