import 'package:amaal_tracker/features/qibla/utils/qibla_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('QiblaCalculator Tests', () {
    test('Calculates correct Qibla bearing for London, UK', () {
      // London coordinates: 51.5074 N, 0.1278 W
      final bearing = QiblaCalculator.calculateQiblaBearing(51.5074, -0.1278);
      // Expected Qibla bearing is approximately 118.9° (South East)
      expect(bearing, closeTo(118.9, 1.5));
      expect(QiblaCalculator.getDirectionLabel(bearing), equals('South East'));
    });

    test('Calculates correct Qibla bearing for New York, USA', () {
      // New York coordinates: 40.7128 N, 74.0060 W
      final bearing = QiblaCalculator.calculateQiblaBearing(40.7128, -74.0060);
      // Expected Qibla bearing is approximately 58.5° (North East)
      expect(bearing, closeTo(58.5, 1.5));
      expect(QiblaCalculator.getDirectionLabel(bearing), equals('North East'));
    });

    test('Calculates correct Qibla bearing for Tokyo, Japan', () {
      // Tokyo coordinates: 35.6762 N, 139.6503 E
      final bearing = QiblaCalculator.calculateQiblaBearing(35.6762, 139.6503);
      // Expected Qibla bearing is approximately 293.0° (North West)
      expect(bearing, closeTo(293.0, 1.5));
      expect(QiblaCalculator.getDirectionLabel(bearing), equals('North West'));
    });

    test('Cardinal direction label helper returns expected strings', () {
      expect(QiblaCalculator.getDirectionLabel(0.0), equals('North'));
      expect(QiblaCalculator.getDirectionLabel(45.0), equals('North East'));
      expect(QiblaCalculator.getDirectionLabel(90.0), equals('East'));
      expect(QiblaCalculator.getDirectionLabel(135.0), equals('South East'));
      expect(QiblaCalculator.getDirectionLabel(180.0), equals('South'));
      expect(QiblaCalculator.getDirectionLabel(225.0), equals('South West'));
      expect(QiblaCalculator.getDirectionLabel(270.0), equals('West'));
      expect(QiblaCalculator.getDirectionLabel(294.0), equals('North West'));
      expect(QiblaCalculator.getDirectionLabel(315.0), equals('North West'));
    });
  });
}
