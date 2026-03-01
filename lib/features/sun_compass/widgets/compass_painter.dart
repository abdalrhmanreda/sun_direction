import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:sun_direction/features/sun_compass/sun_compass_controller.dart';

/// Compass rose painter that adapts fully to [trackingMode].
///
/// **Sun mode (light)** — frosted-white translucent disc, navy labels/ticks,
/// warm golden sun indicator with rotating rays.
///
/// **Moon mode (dark)** — deep-space dark disc, white labels, blue/silver
/// moon phase indicator.
class CompassPainter extends CustomPainter {
  final double targetAngleRad;
  final double rayRotation;
  final bool isDaytime;
  final TrackingMode trackingMode;
  final double moonIllumination;
  final double sunriseAzDeg;
  final double sunsetAzDeg;
  final double sunAltitudeDeg;

  const CompassPainter({
    required this.targetAngleRad,
    required this.rayRotation,
    required this.isDaytime,
    required this.trackingMode,
    required this.moonIllumination,
    required this.sunriseAzDeg,
    required this.sunsetAzDeg,
    required this.sunAltitudeDeg,
  });

  bool get _isMoon => trackingMode == TrackingMode.moon;

  // ── Dynamic colour palette ─────────────────────────────────────────────────

  Color get _primaryColor =>
      _isMoon ? const Color(0xFFB8D4F0) : const Color(0xFFFFD700);
  Color get _glowColor =>
      _isMoon ? const Color(0xFF7EB8FF) : const Color(0xFFFF8C00);

  // Ring/tick/label accent colour
  Color get _ringColor => _isMoon
      ? const Color(0xFF4A78C4) // blue for moon
      : const Color(0xFF1A3A6C); // navy for sun light theme

  Color get _arcColor =>
      _isMoon ? const Color(0xFF7EB8FF) : const Color(0xFFFFD700);

  // Cardinal text colours
  Color get _cardinalColor =>
      _isMoon ? Colors.white.withValues(alpha: 0.92) : const Color(0xFF0D2137);

  Color get _interCardinalColor => _isMoon
      ? _ringColor.withValues(alpha: 0.70)
      : const Color(0xFF1A3A5C).withValues(alpha: 0.60);

  // Centre dot colour
  Color get _centerDotColor => _isMoon
      ? Colors.white.withValues(alpha: 0.90)
      : const Color(0xFF0D2137).withValues(alpha: 0.80);

  // ── Main paint ─────────────────────────────────────────────────────────────

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    _drawBackground(canvas, center, radius);
    _drawGlowRings(canvas, center, radius);
    if (!_isMoon) _drawSunPathArc(canvas, center, radius);
    _drawTicks(canvas, center, radius);
    _drawCardinals(canvas, center, radius);
    _drawNorthArrow(canvas, center, radius);
    _drawDashedLineToTarget(canvas, center, radius);
    if (_isMoon) {
      _drawMoonIndicator(canvas, center, radius);
    } else {
      _drawSunRays(canvas, center, radius);
      _drawSunIndicator(canvas, center, radius);
    }
    _drawCenterDot(canvas, center);
  }

  // ── Background ─────────────────────────────────────────────────────────────

  void _drawBackground(Canvas canvas, Offset center, double radius) {
    // Main disc: frosted white (sun) or deep space (moon)
    canvas.drawCircle(
      center,
      radius * 0.93,
      Paint()
        ..color = (_isMoon ? const Color(0xFF030818) : Colors.white)
            .withValues(alpha: _isMoon ? 0.88 : 0.30)
        ..style = PaintingStyle.fill,
    );

    // Vignette — inward shadow for depth
    canvas.drawCircle(
      center,
      radius * 0.93,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.transparent,
            (_isMoon ? Colors.black : const Color(0xFF1A3A5C))
                .withValues(alpha: _isMoon ? 0.45 : 0.12),
          ],
          stops: const [0.55, 1.0],
        ).createShader(Rect.fromCircle(center: center, radius: radius * 0.93)),
    );
  }

  // ── Glow rings ─────────────────────────────────────────────────────────────

  void _drawGlowRings(Canvas canvas, Offset center, double radius) {
    // Outer border
    canvas.drawCircle(
        center,
        radius * 0.93,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = _isMoon ? 2.5 : 1.6
          ..color = _ringColor.withValues(alpha: _isMoon ? 0.70 : 0.50));
    // Mid guide
    canvas.drawCircle(
        center,
        radius * 0.72,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.8
          ..color = _ringColor.withValues(alpha: _isMoon ? 0.20 : 0.16));
    // Inner guide
    canvas.drawCircle(
        center,
        radius * 0.42,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.6
          ..color = _ringColor.withValues(alpha: _isMoon ? 0.15 : 0.12));
  }

  // ── Sun path arc ───────────────────────────────────────────────────────────

  void _drawSunPathArc(Canvas canvas, Offset center, double radius) {
    final arcR = radius * 0.82;
    double azToCanvas(double deg) => deg * math.pi / 180 - math.pi / 2;

    final startAngle = azToCanvas(sunriseAzDeg);
    double sweep = azToCanvas(sunsetAzDeg) - startAngle;
    if (sweep < 0) sweep += 2 * math.pi;
    if (sweep > math.pi) sweep = math.pi;

    final arcPaint = Paint()
      ..color = _arcColor.withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    final arcPath = Path()
      ..addArc(
          Rect.fromCircle(center: center, radius: arcR), startAngle, sweep);

    const dashLen = 8.0;
    const gapLen = 6.0;
    for (final metric in arcPath.computeMetrics()) {
      double dist = 0;
      bool drawing = true;
      while (dist < metric.length) {
        final seg = drawing ? dashLen : gapLen;
        final end = (dist + seg).clamp(0.0, metric.length);
        if (drawing) canvas.drawPath(metric.extractPath(dist, end), arcPaint);
        dist = end;
        drawing = !drawing;
      }
    }

    _drawAzimuthMarker(canvas, center, arcR, azToCanvas(sunriseAzDeg),
        const Color(0xFFFF9500));
    _drawAzimuthMarker(
        canvas, center, arcR, azToCanvas(sunsetAzDeg), const Color(0xFFFF4D4D));
  }

  void _drawAzimuthMarker(
      Canvas canvas, Offset center, double r, double angle, Color color) {
    final pt = Offset(
      center.dx + r * math.cos(angle),
      center.dy + r * math.sin(angle),
    );
    canvas.drawCircle(pt, 4.5, Paint()..color = color);
    canvas.drawCircle(
        pt,
        4.5,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.35)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1);
  }

  // ── Ticks ──────────────────────────────────────────────────────────────────

  void _drawTicks(Canvas canvas, Offset center, double radius) {
    for (int i = 0; i < 72; i++) {
      final angle = i * 5.0 * math.pi / 180 - math.pi / 2;
      final isMajor = i % 9 == 0;
      final isMedium = i % 3 == 0;
      final outerR = radius * 0.93;
      final innerR = isMajor
          ? radius * 0.78
          : isMedium
              ? radius * 0.85
              : radius * 0.89;

      final majorAlpha = _isMoon ? 0.90 : 0.75;
      final medAlpha = _isMoon ? 0.45 : 0.38;
      final minAlpha = _isMoon ? 0.22 : 0.18;

      canvas.drawLine(
        Offset(center.dx + outerR * math.cos(angle),
            center.dy + outerR * math.sin(angle)),
        Offset(center.dx + innerR * math.cos(angle),
            center.dy + innerR * math.sin(angle)),
        Paint()
          ..strokeWidth = isMajor ? 2.0 : 1.0
          ..strokeCap = StrokeCap.round
          ..color = isMajor
              ? _ringColor.withValues(alpha: majorAlpha)
              : _ringColor.withValues(alpha: isMedium ? medAlpha : minAlpha),
      );
    }
  }

  // ── Cardinals ──────────────────────────────────────────────────────────────

  void _drawCardinals(Canvas canvas, Offset center, double radius) {
    const labels = ['N', 'NE', 'E', 'SE', 'S', 'SW', 'W', 'NW'];
    const angles = [0, 45, 90, 135, 180, 225, 270, 315];
    for (int i = 0; i < labels.length; i++) {
      final isCardinal = i % 2 == 0;
      final r = isCardinal ? radius * 0.64 : radius * 0.67;
      final a = angles[i] * math.pi / 180 - math.pi / 2;
      final tp = TextPainter(
        text: TextSpan(
          text: labels[i],
          style: TextStyle(
            color: labels[i] == 'N'
                ? const Color(0xFFFF4D4D)
                : isCardinal
                    ? _cardinalColor
                    : _interCardinalColor,
            fontSize: isCardinal ? (labels[i] == 'N' ? 17 : 14) : 10,
            fontWeight: isCardinal ? FontWeight.w700 : FontWeight.w500,
            letterSpacing: 0.5,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(
        canvas,
        Offset(center.dx + r * math.cos(a) - tp.width / 2,
            center.dy + r * math.sin(a) - tp.height / 2),
      );
    }
  }

  // ── North arrow ────────────────────────────────────────────────────────────

  void _drawNorthArrow(Canvas canvas, Offset center, double radius) {
    final tip = Offset(center.dx, center.dy - radius * 0.91);
    final l = Offset(center.dx - 5, center.dy - radius * 0.81);
    final r = Offset(center.dx + 5, center.dy - radius * 0.81);
    canvas.drawPath(
        Path()
          ..moveTo(tip.dx, tip.dy)
          ..lineTo(l.dx, l.dy)
          ..lineTo(r.dx, r.dy)
          ..close(),
        Paint()
          ..color = const Color(0xFFFF4D4D)
          ..style = PaintingStyle.fill);
    canvas.drawPath(
        Path()
          ..moveTo(tip.dx, tip.dy)
          ..lineTo(l.dx, l.dy)
          ..lineTo(r.dx, r.dy)
          ..close(),
        Paint()
          ..color = (_isMoon ? Colors.white : const Color(0xFF1A3A5C))
              .withValues(alpha: _isMoon ? 0.30 : 0.20)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.8);
  }

  // ── Dashed line to target ──────────────────────────────────────────────────

  void _drawDashedLineToTarget(Canvas canvas, Offset center, double radius) {
    final tR = radius * 0.82;
    final angle = targetAngleRad - math.pi / 2;
    final target = Offset(
      center.dx + tR * math.cos(angle),
      center.dy + tR * math.sin(angle),
    );
    final total = (target - center).distance;
    final dir = (target - center) / total;
    final paint = Paint()
      ..color = _primaryColor.withValues(alpha: _isMoon ? 0.22 : 0.35)
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;

    double drawn = 0;
    bool drawing = true;
    while (drawn < total) {
      final seg = drawing ? 7.0 : 5.0;
      final end = math.min(drawn + seg, total);
      if (drawing) {
        canvas.drawLine(center + dir * drawn, center + dir * end, paint);
      }
      drawn = end;
      drawing = !drawing;
    }
  }

  // ── Sun: animated rays ─────────────────────────────────────────────────────

  void _drawSunRays(Canvas canvas, Offset center, double radius) {
    final sunR = radius * 0.82;
    final angle = targetAngleRad - math.pi / 2;
    final sc = Offset(
      center.dx + sunR * math.cos(angle),
      center.dy + sunR * math.sin(angle),
    );
    const rayCount = 12;
    final paint = Paint()
      ..color = _primaryColor.withValues(alpha: 0.70)
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    for (int i = 0; i < rayCount; i++) {
      final a = rayRotation * 2 * math.pi + (i * 2 * math.pi / rayCount);
      final inner = 13.0;
      final outer = 20.0 + 4 * math.sin(rayRotation * 2 * math.pi + i);
      canvas.drawLine(
        Offset(sc.dx + inner * math.cos(a), sc.dy + inner * math.sin(a)),
        Offset(sc.dx + outer * math.cos(a), sc.dy + outer * math.sin(a)),
        paint,
      );
    }
  }

  // ── Sun: disc ──────────────────────────────────────────────────────────────

  void _drawSunIndicator(Canvas canvas, Offset center, double radius) {
    final sunR = radius * 0.82;
    final angle = targetAngleRad - math.pi / 2;
    final sc = Offset(
      center.dx + sunR * math.cos(angle),
      center.dy + sunR * math.sin(angle),
    );
    for (int i = 4; i >= 1; i--) {
      canvas.drawCircle(sc, 11.0 + i * 5.0,
          Paint()..color = _glowColor.withValues(alpha: 0.08 * i));
    }
    canvas.drawCircle(
        sc,
        11.0,
        Paint()
          ..shader = RadialGradient(
            colors: [Colors.white, _primaryColor, _glowColor],
            stops: const [0.0, 0.45, 1.0],
          ).createShader(Rect.fromCircle(center: sc, radius: 11.0)));
    canvas.drawCircle(
        sc,
        11.0,
        Paint()
          ..color = _primaryColor.withValues(alpha: 0.60)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5);
  }

  // ── Moon: phase disc ───────────────────────────────────────────────────────

  void _drawMoonIndicator(Canvas canvas, Offset center, double radius) {
    final moonR = radius * 0.82;
    final angle = targetAngleRad - math.pi / 2;
    final mc = Offset(
      center.dx + moonR * math.cos(angle),
      center.dy + moonR * math.sin(angle),
    );
    const r = 12.0;

    for (int i = 4; i >= 1; i--) {
      canvas.drawCircle(mc, r + i * 5.0,
          Paint()..color = const Color(0xFF7EB8FF).withValues(alpha: 0.06 * i));
    }

    canvas.drawCircle(
        mc,
        r,
        Paint()
          ..shader = RadialGradient(
            colors: [
              Colors.white,
              const Color(0xFFB8D4F0),
              const Color(0xFF4A78C4)
            ],
            stops: const [0.0, 0.5, 1.0],
          ).createShader(Rect.fromCircle(center: mc, radius: r)));

    canvas.save();
    canvas.clipPath(Path()..addOval(Rect.fromCircle(center: mc, radius: r)));
    final shadowX = mc.dx + r * (1 - 2 * moonIllumination);
    canvas.drawOval(
      Rect.fromCenter(
          center: Offset(shadowX, mc.dy), width: r * 2, height: r * 2),
      Paint()..color = const Color(0xFF030818).withValues(alpha: 0.88),
    );
    canvas.restore();

    canvas.drawCircle(
        mc,
        r,
        Paint()
          ..color = const Color(0xFF7EB8FF).withValues(alpha: 0.6)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2);
  }

  // ── Centre dot ─────────────────────────────────────────────────────────────

  void _drawCenterDot(Canvas canvas, Offset center) {
    canvas.drawCircle(
        center,
        5,
        Paint()
          ..shader = RadialGradient(
            colors: [_ringColor, _ringColor.withValues(alpha: 0)],
          ).createShader(Rect.fromCircle(center: center, radius: 5)));
    canvas.drawCircle(center, 2.5, Paint()..color = _centerDotColor);
  }

  @override
  bool shouldRepaint(CompassPainter old) =>
      old.targetAngleRad != targetAngleRad ||
      old.rayRotation != rayRotation ||
      old.trackingMode != trackingMode ||
      old.moonIllumination != moonIllumination ||
      old.isDaytime != isDaytime;
}
