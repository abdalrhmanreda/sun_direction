import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sun_direction/features/sun_compass/sun_compass_controller.dart';
import 'package:sun_direction/features/sun_compass/widgets/compass_painter.dart';

class CompassWidget extends StatefulWidget {
  final double targetAzimuthDeg;
  final double deviceHeadingDeg;
  final bool isDaytime;
  final TrackingMode trackingMode;
  final double moonIllumination;
  final double sunriseAzDeg;
  final double sunsetAzDeg;
  final double targetAltitudeDeg;

  const CompassWidget({
    super.key,
    required this.targetAzimuthDeg,
    required this.deviceHeadingDeg,
    required this.isDaytime,
    required this.trackingMode,
    required this.moonIllumination,
    required this.sunriseAzDeg,
    required this.sunsetAzDeg,
    required this.targetAltitudeDeg,
  });

  @override
  State<CompassWidget> createState() => _CompassWidgetState();
}

class _CompassWidgetState extends State<CompassWidget>
    with TickerProviderStateMixin {
  late final AnimationController _rayCtrl;
  late final AnimationController _rippleCtrl;
  late final Animation<double> _rippleScale;
  late final Animation<double> _rippleOpacity;

  @override
  void initState() {
    super.initState();
    _rayCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();

    _rippleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _rippleScale = Tween<double>(begin: 0.3, end: 1.4)
        .animate(CurvedAnimation(parent: _rippleCtrl, curve: Curves.easeOut));
    _rippleOpacity = Tween<double>(begin: 0.6, end: 0.0)
        .animate(CurvedAnimation(parent: _rippleCtrl, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _rayCtrl.dispose();
    _rippleCtrl.dispose();
    super.dispose();
  }

  Future<void> _onTap() async {
    HapticFeedback.mediumImpact();
    _rippleCtrl.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final ringRotationRad = -widget.deviceHeadingDeg * math.pi / 180;
    final targetAngleRad = widget.targetAzimuthDeg * math.pi / 180;

    final isMoon = widget.trackingMode == TrackingMode.moon;
    final rippleColor =
        isMoon ? const Color(0xFF7EB8FF) : const Color(0xFFFFD700);

    return GestureDetector(
      onTap: _onTap,
      child: AnimatedBuilder(
        animation: Listenable.merge([_rayCtrl, _rippleCtrl]),
        builder: (context, _) {
          return TweenAnimationBuilder<double>(
            tween: Tween<double>(end: ringRotationRad),
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeOutCubic,
            builder: (context, ringRot, _) {
              return TweenAnimationBuilder<double>(
                tween: Tween<double>(end: targetAngleRad),
                duration: const Duration(milliseconds: 450),
                curve: Curves.easeOutCubic,
                builder: (context, sunAngle, _) {
                  return Stack(
                    alignment: Alignment.center,
                    children: [
                      Transform.rotate(
                        angle: ringRot,
                        child: CustomPaint(
                          painter: CompassPainter(
                            targetAngleRad: sunAngle,
                            rayRotation: _rayCtrl.value,
                            isDaytime: widget.isDaytime,
                            trackingMode: widget.trackingMode,
                            moonIllumination: widget.moonIllumination,
                            sunriseAzDeg: widget.sunriseAzDeg,
                            sunsetAzDeg: widget.sunsetAzDeg,
                            sunAltitudeDeg: widget.targetAltitudeDeg,
                          ),
                          size: Size.infinite,
                        ),
                      ),

                      // Ripple overlay
                      if (_rippleCtrl.isAnimating || _rippleCtrl.value > 0)
                        IgnorePointer(
                          child: Opacity(
                            opacity: _rippleOpacity.value,
                            child: Transform.scale(
                              scale: _rippleScale.value,
                              child: Container(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: rippleColor,
                                    width: 2,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
