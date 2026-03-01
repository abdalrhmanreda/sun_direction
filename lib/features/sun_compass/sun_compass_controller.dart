import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:geolocator/geolocator.dart';

import 'package:sun_direction/core/models/compass_state.dart';
import 'package:sun_direction/core/models/moon_data.dart';
import 'package:sun_direction/core/models/sun_data.dart';
import 'package:sun_direction/core/services/location_service.dart';
import 'package:sun_direction/core/services/solar_service.dart';

enum CompassStatus { initialising, ready, error }

/// Which celestial body the compass is tracking.
enum TrackingMode { sun, moon }

class SunCompassController extends ChangeNotifier {
  SunCompassController({
    LocationService? locationService,
    SolarService? solarService,
  })  : _locationService = locationService ?? LocationService(),
        _solarService = solarService ?? SolarService();

  final LocationService _locationService;
  final SolarService _solarService;

  // ── Public state ──────────────────────────────────────────────────────────
  CompassStatus status = CompassStatus.initialising;
  String? errorMessage;

  TrackingMode trackingMode = TrackingMode.sun;

  SunData? sunData;
  MoonData? moonData;
  CompassState? compassState;

  // ── Internal ──────────────────────────────────────────────────────────────
  StreamSubscription<CompassEvent>? _compassSub;
  StreamSubscription<Position>? _locationSub;
  Position? _cachedPosition; // ignore: unused_field

  static const double _headingThreshold = 1.0;
  double? _lastHeading;

  // ── Mode toggle ───────────────────────────────────────────────────────────

  void setMode(TrackingMode mode) {
    if (trackingMode == mode) return;
    trackingMode = mode;
    _updateCompassState();
    notifyListeners();
  }

  // ── Lifecycle ─────────────────────────────────────────────────────────────

  Future<void> init() async {
    status = CompassStatus.initialising;
    errorMessage = null;
    notifyListeners();

    try {
      final pos = await _locationService.getCurrentPosition();
      _cachedPosition = pos;
      await _computeAll(pos);

      _compassSub = FlutterCompass.events?.listen(_onCompassEvent);

      _locationSub = _locationService.getPositionStream().listen((pos) {
        _cachedPosition = pos;
        _computeAll(pos); // fire-and-forget
      });

      status = CompassStatus.ready;
      notifyListeners();
    } catch (e) {
      status = CompassStatus.error;
      errorMessage = e is Exception
          ? e.toString().replaceFirst('Exception: ', '')
          : e.toString();
      notifyListeners();
    }
  }

  // ── Private helpers ───────────────────────────────────────────────────────

  Future<void> _computeAll(Position pos) async {
    final now = DateTime.now().toUtc();

    // Sun data (async — needs getTimes)
    sunData = await _solarService.calculate(
      latitude: pos.latitude,
      longitude: pos.longitude,
      utcTime: now,
    );

    // Moon data (sync)
    moonData = _solarService.calculateMoon(
      latitude: pos.latitude,
      longitude: pos.longitude,
      utcTime: now,
    );

    _updateCompassState();
  }

  void _onCompassEvent(CompassEvent event) {
    final heading = event.heading;
    if (heading == null) return;

    final last = _lastHeading;
    if (last != null && (_angleDiff(heading, last)).abs() < _headingThreshold) {
      return;
    }
    _lastHeading = heading;
    _updateCompassState();
    notifyListeners();
  }

  void _updateCompassState() {
    final heading = _lastHeading;
    if (heading == null) return;

    // Pick the active azimuth based on current mode
    final double activeAzimuth = trackingMode == TrackingMode.sun
        ? (sunData?.sunAzimuth ?? 0)
        : (moonData?.moonAzimuth ?? 0);

    final relative = (activeAzimuth - heading + 360) % 360;

    compassState = CompassState(
      deviceHeading: heading,
      relativeSunBearing: relative,
      absoluteSunAzimuth: activeAzimuth,
    );
  }

  double _angleDiff(double a, double b) {
    double diff = (a - b) % 360;
    if (diff > 180) diff -= 360;
    return diff;
  }

  @override
  void dispose() {
    _compassSub?.cancel();
    _locationSub?.cancel();
    super.dispose();
  }
}
