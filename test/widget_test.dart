import 'package:flutter_test/flutter_test.dart';
import 'package:sun_direction/core/services/solar_service.dart';

void main() {
  group('SolarService (apsl_sun_calc backed)', () {
    final service = SolarService();

    test('returns valid azimuth [0, 360) for a known mid-latitude location',
        () async {
      final data = await service.calculate(
        latitude: 30.0,
        longitude: 31.0,
        utcTime: DateTime.utc(2026, 6, 21, 10, 0),
      );

      expect(data.sunAzimuth, greaterThanOrEqualTo(0));
      expect(data.sunAzimuth, lessThan(360));
    });

    test('altitude is within [-90, 90]', () async {
      final data = await service.calculate(
        latitude: 30.0,
        longitude: 31.0,
        utcTime: DateTime.utc(2026, 6, 21, 10, 0),
      );

      expect(data.sunAltitude, greaterThanOrEqualTo(-90));
      expect(data.sunAltitude, lessThanOrEqualTo(90));
    });

    test('sunrise is before sunset for temperate location in summer', () async {
      final data = await service.calculate(
        latitude: 30.0,
        longitude: 31.0,
        utcTime: DateTime.utc(2026, 6, 21, 10, 0),
      );

      expect(data.sunrise.isBefore(data.sunset), isTrue);
    });

    test('sun is above horizon at solar noon in Cairo in summer', () async {
      final data = await service.calculate(
        latitude: 30.0,
        longitude: 31.0,
        utcTime: DateTime.utc(2026, 6, 21, 11, 0),
      );

      expect(data.isDaytime, isTrue);
    });
  });
}
