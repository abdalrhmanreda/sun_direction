/// Immutable snapshot of the moon's computed position and illumination.
class MoonData {
  /// Compass bearing 0–360° from True North, clockwise.
  final double moonAzimuth;

  /// Degrees above horizon (positive) or below (negative).
  final double moonAltitude;

  /// Fraction of the moon's disc that is illuminated (0.0 = new, 1.0 = full).
  final double illumination;

  /// Human-readable phase name (e.g. "Waxing Gibbous").
  final String phaseName;

  /// Phase emoji shorthand.
  final String phaseEmoji;

  const MoonData({
    required this.moonAzimuth,
    required this.moonAltitude,
    required this.illumination,
    required this.phaseName,
    required this.phaseEmoji,
  });

  bool get isAboveHorizon => moonAltitude > 0;
}
