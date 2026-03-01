import 'dart:math' as math;

import 'package:apsl_sun_calc/apsl_sun_calc.dart';
import 'package:sun_direction/core/models/moon_data.dart';
import 'package:sun_direction/core/models/sun_data.dart';

/// Delegates all solar & lunar calculations to [SunCalc] (apsl_sun_calc).
///
/// ## Azimuth conversion (applies to both sun & moon)
/// suncalc returns azimuth in radians measured from South, positive CW → West.
/// Formula to get compass bearing from True North CW:
/// ```
/// azimuth_N = (azimuth_suncalc_rad × 180/π  +  180)  mod  360
/// ```
class SolarService {
  // ── Sun ───────────────────────────────────────────────────────────────────

  Future<SunData> calculate({
    required double latitude,
    required double longitude,
    required DateTime utcTime,
  }) async {
    final pos = SunCalc.getSunPosition(utcTime, latitude, longitude);

    final azimuthDeg = (_toDeg((pos['azimuth'] ?? 0).toDouble()) + 180) % 360;
    final altitudeDeg = _toDeg((pos['altitude'] ?? 0).toDouble());

    final epoch = DateTime(utcTime.year, utcTime.month, utcTime.day);
    final times = await SunCalc.getTimes(utcTime, latitude, longitude);

    return SunData(
      sunAzimuth: azimuthDeg,
      sunAltitude: altitudeDeg,
      sunrise: (_validDate(times['sunrise']) ?? epoch).toLocal(),
      sunset: (_validDate(times['sunset']) ?? epoch).toLocal(),
      latitude: latitude,
      longitude: longitude,
    );
  }

  // ── Moon ──────────────────────────────────────────────────────────────────

  MoonData calculateMoon({
    required double latitude,
    required double longitude,
    required DateTime utcTime,
  }) {
    final pos = SunCalc.getMoonPosition(utcTime, latitude, longitude);
    final illum = SunCalc.getMoonIllumination(utcTime);

    final azimuthDeg = (_toDeg((pos['azimuth'] ?? 0).toDouble()) + 180) % 360;
    final altitudeDeg = _toDeg((pos['altitude'] ?? 0).toDouble());
    final fraction = (illum['fraction'] ?? 0).toDouble();
    final phase = (illum['phase'] ?? 0).toDouble();

    return MoonData(
      moonAzimuth: azimuthDeg,
      moonAltitude: altitudeDeg,
      illumination: fraction,
      phaseName: _phaseName(phase),
      phaseEmoji: _phaseEmoji(phase),
    );
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  double _toDeg(double rad) => rad * 180.0 / math.pi;

  DateTime? _validDate(DateTime? d) {
    if (d == null || d.millisecondsSinceEpoch == 0) return null;
    return d;
  }

  String _phaseName(double p) {
    if (p < 0.0625) return 'New Moon';
    if (p < 0.1875) return 'Waxing Crescent';
    if (p < 0.3125) return 'First Quarter';
    if (p < 0.4375) return 'Waxing Gibbous';
    if (p < 0.5625) return 'Full Moon';
    if (p < 0.6875) return 'Waning Gibbous';
    if (p < 0.8125) return 'Last Quarter';
    if (p < 0.9375) return 'Waning Crescent';
    return 'New Moon';
  }

  String _phaseEmoji(double p) {
    if (p < 0.0625) return '🌑';
    if (p < 0.1875) return '🌒';
    if (p < 0.3125) return '🌓';
    if (p < 0.4375) return '🌔';
    if (p < 0.5625) return '🌕';
    if (p < 0.6875) return '🌖';
    if (p < 0.8125) return '🌗';
    if (p < 0.9375) return '🌘';
    return '🌑';
  }
}
