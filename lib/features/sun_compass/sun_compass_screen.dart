import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'package:sun_direction/features/sun_compass/sun_compass_controller.dart';
import 'package:sun_direction/features/sun_compass/widgets/compass_widget.dart';
import 'package:sun_direction/features/sun_compass/widgets/info_card.dart';
import 'package:sun_direction/features/sun_compass/widgets/mode_toggle.dart';
import 'package:sun_direction/features/sun_compass/widgets/next_event_banner.dart';
import 'package:sun_direction/features/sun_compass/widgets/sky_painter.dart';
import 'package:sun_direction/features/sun_compass/widgets/status_badge.dart';

class SunCompassScreen extends StatefulWidget {
  const SunCompassScreen({super.key});

  @override
  State<SunCompassScreen> createState() => _SunCompassScreenState();
}

class _SunCompassScreenState extends State<SunCompassScreen>
    with TickerProviderStateMixin {
  late final AnimationController _entryCtrl;
  late final Animation<double> _fadeAnim;
  late final Animation<Offset> _slideAnim;
  late final AnimationController _twinkleCtrl;

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

    _entryCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1000));
    _fadeAnim = CurvedAnimation(parent: _entryCtrl, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(begin: const Offset(0, 0.1), end: Offset.zero)
        .animate(
            CurvedAnimation(parent: _entryCtrl, curve: Curves.easeOutCubic));

    _twinkleCtrl =
        AnimationController(vsync: this, duration: const Duration(seconds: 3))
          ..repeat();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SunCompassController>().init().then((_) {
        if (mounted) _entryCtrl.forward();
      });
    });
  }

  @override
  void dispose() {
    _entryCtrl.dispose();
    _twinkleCtrl.dispose();
    SystemChrome.setPreferredOrientations(DeviceOrientation.values);
    super.dispose();
  }

  String _fmt(double deg) => '${deg.toStringAsFixed(1)}°';
  String _fmtPct(double frac) => '${(frac * 100).toStringAsFixed(0)}%';
  String _fmtTime(DateTime t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  // Fixed palette for the AnimatedContainer base gradient.
  // SkyPainter draws the detail on top; these just provide the dominant hue.
  static const _sunSkyTop = Color(0xFF3DA9E8);
  static const _sunSkyBot = Color(0xFFFFF8E1);
  static const _moonSkyTop = Color(0xFF020510);
  static const _moonSkyBot = Color(0xFF060D1A);

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Scaffold bg switches so the system nav bar area also matches the theme.
      backgroundColor:
          context.read<SunCompassController>().trackingMode == TrackingMode.moon
              ? const Color(0xFF060D1A)
              : const Color(0xFFFFF8E1),
      body: Consumer<SunCompassController>(
        builder: (context, ctrl, _) {
          final isMoon = ctrl.trackingMode == TrackingMode.moon;
          final sunAlt = ctrl.sunData?.sunAltitude ?? -20;

          return AnimatedBuilder(
            animation: _twinkleCtrl,
            builder: (context, child) {
              return Stack(
                fit: StackFit.expand,
                children: [
                  // Sky gradient (animated)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 700),
                    curve: Curves.easeInOut,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: isMoon
                            ? [_moonSkyTop, _moonSkyBot]
                            : [_sunSkyTop, _sunSkyBot],
                      ),
                    ),
                  ),
                  // Stars / horizon glow
                  CustomPaint(
                    painter: SkyPainter(
                      sunAltitudeDeg: sunAlt,
                      twinkleValue: _twinkleCtrl.value,
                      trackingMode: ctrl.trackingMode,
                    ),
                  ),
                  child!,
                ],
              );
            },
            child: _buildContent(ctrl),
          );
        },
      ),
    );
  }

  Widget _buildContent(SunCompassController ctrl) {
    return switch (ctrl.status) {
      CompassStatus.initialising => _buildLoading(),
      CompassStatus.error => _buildError(ctrl.errorMessage ?? 'Unknown error'),
      CompassStatus.ready => _buildReady(ctrl),
    };
  }

  // ── Loading ───────────────────────────────────────────────────────────────

  Widget _buildLoading() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _SunLoader(),
          const SizedBox(height: 28),
          const Text('Acquiring position…',
              style: TextStyle(
                  color: Color(0xFF8AB4D4), fontSize: 15, letterSpacing: 0.6)),
          const SizedBox(height: 8),
          const Text('Calculating celestial positions',
              style: TextStyle(
                  color: Color(0xFF4A6B8A), fontSize: 12, letterSpacing: 0.4)),
        ],
      ),
    );
  }

  // ── Error ─────────────────────────────────────────────────────────────────

  Widget _buildError(String msg) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFFF6B6B).withValues(alpha: 0.15),
                border: Border.all(
                    color: const Color(0xFFFF6B6B).withValues(alpha: 0.4),
                    width: 1.5),
              ),
              child: const Icon(Icons.location_off_rounded,
                  color: Color(0xFFFF6B6B), size: 38),
            ),
            const SizedBox(height: 24),
            Text(msg,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: Color(0xFFD0E4F7), fontSize: 15, height: 1.6)),
            const SizedBox(height: 32),
            _RetryButton(
                onTap: () => context.read<SunCompassController>().init()),
          ],
        ),
      ),
    );
  }

  // ── Ready ─────────────────────────────────────────────────────────────────

  Widget _buildReady(SunCompassController ctrl) {
    final isMoon = ctrl.trackingMode == TrackingMode.moon;
    final sun = ctrl.sunData;
    final moon = ctrl.moonData;
    final compass = ctrl.compassState;

    final heading = compass?.deviceHeading ?? 0;
    final isDaytime = sun?.isDaytime ?? false;
    final sunAlt = sun?.sunAltitude ?? -20;

    final targetAz = isMoon ? (moon?.moonAzimuth ?? 0) : (sun?.sunAzimuth ?? 0);
    final targetAlt = isMoon ? (moon?.moonAltitude ?? 0) : sunAlt;
    final moonIllum = moon?.illumination ?? 0;

    return FadeTransition(
      opacity: _fadeAnim,
      child: SlideTransition(
        position: _slideAnim,
        child: SafeArea(
          child: Column(
            children: [
              // ── Mode toggle ───────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                child: ModeToggle(
                  mode: ctrl.trackingMode,
                  onChanged: ctrl.setMode,
                ),
              ),

              const SizedBox(height: 10),

              // ── Header ────────────────────────────────────────────────────
              _Header(
                heading: heading,
                isMoon: isMoon,
                phaseName: moon?.phaseName,
                phaseEmoji: moon?.phaseEmoji,
              ),

              // ── Status / event row ────────────────────────────────────────
              if (!isMoon && sun != null)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 10,
                    runSpacing: 8,
                    children: [
                      StatusBadge(isDaytime: isDaytime),
                      if (sun.sunrise != sun.sunset)
                        NextEventBanner(
                            sunrise: sun.sunrise, sunset: sun.sunset),
                    ],
                  ),
                ),

              // Moon: phase + above-horizon badge
              if (isMoon && moon != null)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 10,
                    runSpacing: 8,
                    children: [
                      _MoonPhaseBadge(
                          emoji: moon.phaseEmoji, name: moon.phaseName),
                      _HorizonBadge(isAbove: moon.isAboveHorizon),
                    ],
                  ),
                ),

              // ── Compass ───────────────────────────────────────────────────
              Expanded(
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: CompassWidget(
                      targetAzimuthDeg: targetAz,
                      deviceHeadingDeg: heading,
                      isDaytime: isDaytime,
                      trackingMode: ctrl.trackingMode,
                      moonIllumination: moonIllum,
                      sunriseAzDeg: 90.0,
                      sunsetAzDeg: 270.0,
                      targetAltitudeDeg: targetAlt,
                    ),
                  ),
                ),
              ),

              // Tap hint
              Text(
                '↑  tap compass to pulse  ↑',
                style: TextStyle(
                  color: isMoon
                      ? Colors.white.withValues(alpha: 0.22)
                      : const Color(0xFF1A3A5C).withValues(alpha: 0.38),
                  fontSize: 10,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 10),

              // ── Info panel ────────────────────────────────────────────────
              isMoon
                  ? _MoonInfoPanel(
                      moon: moon,
                      compass: compass,
                      fmtDeg: _fmt,
                      fmtPct: _fmtPct)
                  : _SunInfoPanel(
                      sun: sun,
                      compass: compass,
                      fmtDeg: _fmt,
                      fmtTime: _fmtTime),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Header
// ─────────────────────────────────────────────────────────────────────────────
class _Header extends StatelessWidget {
  const _Header({
    required this.heading,
    required this.isMoon,
    required this.phaseName,
    required this.phaseEmoji,
  });
  final double heading;
  final bool isMoon;
  final String? phaseName;
  final String? phaseEmoji;

  String get _dir {
    const d = [
      'N',
      'NNE',
      'NE',
      'ENE',
      'E',
      'ESE',
      'SE',
      'SSE',
      'S',
      'SSW',
      'SW',
      'WSW',
      'W',
      'WNW',
      'NW',
      'NNW'
    ];
    return d[((heading / 22.5).round() % 16).toInt()];
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 6),
      child: Row(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 400),
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isMoon
                    ? [const Color(0xFF4A90D9), const Color(0xFF7B5EA7)]
                    : [const Color(0xFFFFD700), const Color(0xFFFF6B35)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: (isMoon
                          ? const Color(0xFF4A90D9)
                          : const Color(0xFFFFD700))
                      .withValues(alpha: 0.45),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(
              isMoon ? Icons.nightlight_round : Icons.wb_sunny_rounded,
              color: Colors.white,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: Text(
                  isMoon ? 'Moon Direction' : 'Sun Direction',
                  key: ValueKey(isMoon),
                  style: TextStyle(
                    color: isMoon ? Colors.white : const Color(0xFF0D2137),
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: Text(
                  isMoon
                      ? '${phaseEmoji ?? ''} ${phaseName ?? 'Moon'} · Facing $_dir'
                      : 'Real-time solar compass · Facing $_dir',
                  key: ValueKey('$isMoon$phaseName'),
                  style: TextStyle(
                    color: isMoon
                        ? Colors.white.withValues(alpha: 0.5)
                        : const Color(0xFF1A3A5C).withValues(alpha: 0.7),
                    fontSize: 11,
                    letterSpacing: 0.4,
                  ),
                ),
              ),
            ],
          ),
          const Spacer(),
          _LiveDot(),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Moon-specific badges
// ─────────────────────────────────────────────────────────────────────────────
class _MoonPhaseBadge extends StatelessWidget {
  const _MoonPhaseBadge({required this.emoji, required this.name});
  final String emoji;
  final String name;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF4A78C4).withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
            color: const Color(0xFF7EB8FF).withValues(alpha: 0.45), width: 1),
      ),
      child: Text(
        '$emoji  $name',
        style: const TextStyle(
          color: Color(0xFFB8D4F0),
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}

class _HorizonBadge extends StatelessWidget {
  const _HorizonBadge({required this.isAbove});
  final bool isAbove;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: (isAbove ? const Color(0xFF4EE44E) : const Color(0xFF888888))
            .withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: (isAbove ? const Color(0xFF4EE44E) : const Color(0xFF888888))
              .withValues(alpha: 0.45),
          width: 1,
        ),
      ),
      child: Text(
        isAbove ? '🌙 Above horizon' : '🌑 Below horizon',
        style: TextStyle(
          color: isAbove
              ? const Color(0xFF4EE44E)
              : Colors.white.withValues(alpha: 0.5),
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Info panels
// ─────────────────────────────────────────────────────────────────────────────
class _SunInfoPanel extends StatelessWidget {
  const _SunInfoPanel(
      {required this.sun,
      required this.compass,
      required this.fmtDeg,
      required this.fmtTime});
  final sun;
  final compass;
  final String Function(double) fmtDeg;
  final String Function(DateTime) fmtTime;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          Row(children: [
            Expanded(
                child: InfoCard(
                    icon: Icons.explore_rounded,
                    label: 'HEADING',
                    value:
                        compass != null ? fmtDeg(compass!.deviceHeading) : '—',
                    iconColor: const Color(0xFF4A90D9),
                    isDark: false)),
            const SizedBox(width: 10),
            Expanded(
                child: InfoCard(
                    icon: Icons.wb_sunny_outlined,
                    label: 'SUN AZIMUTH',
                    value: sun != null ? fmtDeg(sun!.sunAzimuth) : '—',
                    iconColor: const Color(0xFFFF8C00),
                    isDark: false)),
          ]),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(
                child: InfoCard(
                    icon: Icons.wb_twilight_rounded,
                    label: 'SUNRISE',
                    value: sun != null ? fmtTime(sun!.sunrise) : '—',
                    iconColor: const Color(0xFFFF9500),
                    isDark: false)),
            const SizedBox(width: 10),
            Expanded(
                child: InfoCard(
                    icon: Icons.nights_stay_rounded,
                    label: 'SUNSET',
                    value: sun != null ? fmtTime(sun!.sunset) : '—',
                    iconColor: const Color(0xFFE53935),
                    isDark: false)),
          ]),
          if (sun != null && compass != null) ...[
            const SizedBox(height: 10),
            Row(children: [
              Expanded(
                  child: InfoCard(
                      icon: Icons.trending_up_rounded,
                      label: 'ALTITUDE',
                      value: fmtDeg(sun!.sunAltitude),
                      iconColor: const Color(0xFF2E7D32),
                      isDark: false)),
              const SizedBox(width: 10),
              Expanded(
                  child: InfoCard(
                      icon: Icons.navigation_rounded,
                      label: 'REL. BEARING',
                      value: fmtDeg(compass!.relativeSunBearing),
                      iconColor: const Color(0xFF6A1B9A),
                      isDark: false)),
            ]),
          ],
        ],
      ),
    );
  }
}

class _MoonInfoPanel extends StatelessWidget {
  const _MoonInfoPanel(
      {required this.moon,
      required this.compass,
      required this.fmtDeg,
      required this.fmtPct});
  final moon;
  final compass;
  final String Function(double) fmtDeg;
  final String Function(double) fmtPct;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          Row(children: [
            Expanded(
                child: InfoCard(
                    icon: Icons.explore_rounded,
                    label: 'HEADING',
                    value:
                        compass != null ? fmtDeg(compass!.deviceHeading) : '—',
                    iconColor: const Color(0xFF4A90D9))),
            const SizedBox(width: 10),
            Expanded(
                child: InfoCard(
                    icon: Icons.nightlight_round,
                    label: 'MOON AZIMUTH',
                    value: moon != null ? fmtDeg(moon!.moonAzimuth) : '—',
                    iconColor: const Color(0xFFB8D4F0))),
          ]),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(
                child: InfoCard(
                    icon: Icons.brightness_2_rounded,
                    label: 'ILLUMINATION',
                    value: moon != null ? fmtPct(moon!.illumination) : '—',
                    iconColor: const Color(0xFFFFE082))),
            const SizedBox(width: 10),
            Expanded(
                child: InfoCard(
                    icon: Icons.trending_up_rounded,
                    label: 'ALTITUDE',
                    value: moon != null ? fmtDeg(moon!.moonAltitude) : '—',
                    iconColor: const Color(0xFF50FA7B))),
          ]),
          if (moon != null && compass != null) ...[
            const SizedBox(height: 10),
            Row(children: [
              Expanded(
                  child: InfoCard(
                      icon: Icons.navigation_rounded,
                      label: 'REL. BEARING',
                      value: fmtDeg(compass!.relativeSunBearing),
                      iconColor: const Color(0xFFBD93F9))),
              const SizedBox(width: 10),
              Expanded(
                  child: InfoCard(
                      icon: Icons.auto_awesome_rounded,
                      label: 'PHASE',
                      value: moon!.phaseName,
                      iconColor: const Color(0xFF7EB8FF))),
            ]),
          ],
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Live dot
// ─────────────────────────────────────────────────────────────────────────────
class _LiveDot extends StatefulWidget {
  @override
  State<_LiveDot> createState() => _LiveDotState();
}

class _LiveDotState extends State<_LiveDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 800))
      ..repeat(reverse: true);
    _opacity = Tween<double>(begin: 0.3, end: 1.0).animate(_ctrl);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: Row(
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: const BoxDecoration(
                color: Color(0xFF4EE44E), shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          const Text('LIVE',
              style: TextStyle(
                  color: Color(0xFF4EE44E),
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.3)),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Retry button
// ─────────────────────────────────────────────────────────────────────────────
class _RetryButton extends StatelessWidget {
  const _RetryButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
              colors: [Color(0xFF2A5298), Color(0xFF1E3A5F)]),
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
                color: const Color(0xFF2A5298).withValues(alpha: 0.5),
                blurRadius: 20,
                offset: const Offset(0, 6)),
          ],
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.refresh_rounded, color: Colors.white, size: 18),
            SizedBox(width: 8),
            Text('Try Again',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.4)),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Animated loading spinner
// ─────────────────────────────────────────────────────────────────────────────
class _SunLoader extends StatefulWidget {
  @override
  State<_SunLoader> createState() => _SunLoaderState();
}

class _SunLoaderState extends State<_SunLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl =
        AnimationController(vsync: this, duration: const Duration(seconds: 3))
          ..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) => Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 90,
            height: 90,
            child: CircularProgressIndicator(
                value: null,
                strokeWidth: 2,
                color: const Color(0xFFFFD700).withValues(alpha: 0.3)),
          ),
          Transform.rotate(
            angle: _ctrl.value * 2 * math.pi,
            child: Container(
              width: 68,
              height: 68,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const RadialGradient(colors: [
                  Colors.white,
                  Color(0xFFFFD700),
                  Color(0xFFFF8C00),
                  Color(0xFF1E3A5F)
                ], stops: [
                  0.0,
                  0.3,
                  0.65,
                  1.0
                ]),
                boxShadow: [
                  BoxShadow(
                      color: Color(0x8DFFD700),
                      blurRadius: 30,
                      spreadRadius: 5),
                ],
              ),
              child: const Icon(Icons.wb_sunny_rounded,
                  color: Colors.white, size: 32),
            ),
          ),
        ],
      ),
    );
  }
}
