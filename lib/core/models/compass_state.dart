/// Snapshot of the device compass + computed sun bearing at a single instant.
class CompassState {
  /// Device heading in degrees from Magnetic North (0-360), clockwise.
  final double deviceHeading;

  /// Direction to the sun relative to the device's current heading.
  /// 0° means the sun is directly ahead, 180° means directly behind.
  final double relativeSunBearing;

  /// True azimuth of the sun (absolute, from geographic North).
  final double absoluteSunAzimuth;

  const CompassState({
    required this.deviceHeading,
    required this.relativeSunBearing,
    required this.absoluteSunAzimuth,
  });
}
