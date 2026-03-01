import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:sun_direction/features/sun_compass/sun_compass_controller.dart';

/// Full-screen sky painter.
///
/// **Sun mode (light)**: always-bright clear sky gradient with a warm sun
/// halo and soft cloud wisps. Ignores actual sun altitude — aesthetic only.
///
/// **Moon mode (dark)**: always deep space + twinkling blue-tinted stars +
/// a cool silver moonlight horizon glow.
class SkyPainter extends CustomPainter {
  final double sunAltitudeDeg;
  final double twinkleValue;
  final TrackingMode trackingMode;

  const SkyPainter({
    required this.sunAltitudeDeg,
    required this.twinkleValue,
    required this.trackingMode,
  });

  bool get _isMoon => trackingMode == TrackingMode.moon;

  @override
  void paint(Canvas canvas, Size size) {
    if (_isMoon) {
      _drawMoonSky(canvas, size);
    } else {
      _drawSunSky(canvas, size);
    }
  }

  // ── Sun Mode: bright clear sky ────────────────────────────────────────────

  void _drawSunSky(Canvas canvas, Size size) {
    // Base gradient: cerulean sky → warm cream
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF3DA9E8), // clear sky blue
            Color(0xFF7EC8F0), // lighter mid-sky
            Color(0xFFFFE0B2), // warm horizon glow
            Color(0xFFFFF8E1), // creamy ground light
          ],
          stops: [0.0, 0.45, 0.78, 1.0],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height)),
    );

    // Soft sun halo in upper area
    final haloCenter = Offset(size.width * 0.62, size.height * 0.18);
    canvas.drawCircle(
      haloCenter,
      size.width * 0.42,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.white.withValues(alpha: 0.45),
            const Color(0xFFFFD54F).withValues(alpha: 0.15),
            Colors.transparent,
          ],
          stops: const [0.0, 0.45, 1.0],
        ).createShader(
          Rect.fromCircle(center: haloCenter, radius: size.width * 0.42),
        ),
    );

    // A few soft cloud wisps
    _drawCloud(canvas, Offset(size.width * 0.15, size.height * 0.12),
        size.width * 0.22);
    _drawCloud(canvas, Offset(size.width * 0.78, size.height * 0.25),
        size.width * 0.18);
    _drawCloud(canvas, Offset(size.width * 0.45, size.height * 0.08),
        size.width * 0.14);

    // Warm bottom glow
    canvas.drawRect(
      Rect.fromLTWH(0, size.height * 0.65, size.width, size.height * 0.35),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [
            const Color(0xFFFFCC02).withValues(alpha: 0.18),
            Colors.transparent,
          ],
        ).createShader(
          Rect.fromLTWH(0, size.height * 0.65, size.width, size.height * 0.35),
        ),
    );
  }

  void _drawCloud(Canvas canvas, Offset center, double w) {
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.55);
    final h = w * 0.38;
    canvas.drawOval(
        Rect.fromCenter(center: center, width: w, height: h), paint);
    canvas.drawOval(
        Rect.fromCenter(
            center: Offset(center.dx - w * 0.22, center.dy + h * 0.1),
            width: w * 0.6,
            height: h * 0.8),
        paint);
    canvas.drawOval(
        Rect.fromCenter(
            center: Offset(center.dx + w * 0.22, center.dy + h * 0.1),
            width: w * 0.55,
            height: h * 0.75),
        paint);
  }

  // ── Moon Mode: deep space ─────────────────────────────────────────────────

  void _drawMoonSky(Canvas canvas, Size size) {
    // Deep space gradient
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF020510), Color(0xFF060D1A)],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height)),
    );

    // Stars
    final rng = math.Random(42);
    for (int i = 0; i < 150; i++) {
      final x = rng.nextDouble() * size.width;
      final y = rng.nextDouble() * size.height * 0.9;
      final r = 0.5 + rng.nextDouble() * 1.4;
      final phase = (i * 0.37 + twinkleValue * 2 * math.pi) % (2 * math.pi);
      final alpha = (0.9 * (0.5 + 0.5 * math.sin(phase))).clamp(0.0, 1.0);
      canvas.drawCircle(
        Offset(x, y),
        r,
        Paint()..color = const Color(0xFFD0E8FF).withValues(alpha: alpha),
      );
    }

    // Silver moonlight horizon glow
    canvas.drawRect(
      Rect.fromLTWH(0, size.height * 0.55, size.width, size.height * 0.45),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [
            const Color(0xFF2A4A7B).withValues(alpha: 0.3),
            Colors.transparent,
          ],
        ).createShader(
          Rect.fromLTWH(0, size.height * 0.55, size.width, size.height * 0.45),
        ),
    );
  }

  @override
  bool shouldRepaint(SkyPainter old) =>
      old.trackingMode != trackingMode ||
      old.twinkleValue != twinkleValue ||
      old.sunAltitudeDeg != sunAltitudeDeg;
}
