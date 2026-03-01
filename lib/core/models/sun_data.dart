/// Immutable value object that holds all computed solar data for a given
/// moment and geographic position.
class SunData {
  final double sunAzimuth; // Degrees from North (0-360), clockwise
  final double sunAltitude; // Degrees above horizon (-90 to +90)
  final DateTime sunrise;
  final DateTime sunset;
  final double latitude;
  final double longitude;

  const SunData({
    required this.sunAzimuth,
    required this.sunAltitude,
    required this.sunrise,
    required this.sunset,
    required this.latitude,
    required this.longitude,
  });

  /// Whether the sun is currently above the horizon.
  bool get isDaytime => sunAltitude > 0;

  SunData copyWith({
    double? sunAzimuth,
    double? sunAltitude,
    DateTime? sunrise,
    DateTime? sunset,
    double? latitude,
    double? longitude,
  }) {
    return SunData(
      sunAzimuth: sunAzimuth ?? this.sunAzimuth,
      sunAltitude: sunAltitude ?? this.sunAltitude,
      sunrise: sunrise ?? this.sunrise,
      sunset: sunset ?? this.sunset,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }
}
