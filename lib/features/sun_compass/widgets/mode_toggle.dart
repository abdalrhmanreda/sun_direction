import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sun_direction/features/sun_compass/sun_compass_controller.dart';

/// Beautiful pill-shaped segmented toggle that switches between Sun and Moon
/// tracking modes. Animates the active indicator with a smooth slide.
class ModeToggle extends StatelessWidget {
  const ModeToggle({
    super.key,
    required this.mode,
    required this.onChanged,
  });

  final TrackingMode mode;
  final void Function(TrackingMode) onChanged;

  @override
  Widget build(BuildContext context) {
    final isSun = mode == TrackingMode.sun;

    return Container(
      height: 44,
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.12),
          width: 1,
        ),
      ),
      child: Stack(
        children: [
          // Sliding indicator
          AnimatedAlign(
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOutCubic,
            alignment: isSun ? Alignment.centerLeft : Alignment.centerRight,
            child: FractionallySizedBox(
              widthFactor: 0.5,
              child: Container(
                margin: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isSun
                        ? [const Color(0xFFFFD700), const Color(0xFFFF8C00)]
                        : [const Color(0xFF4A90D9), const Color(0xFF7B5EA7)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(26),
                  boxShadow: [
                    BoxShadow(
                      color: (isSun
                              ? const Color(0xFFFFD700)
                              : const Color(0xFF4A90D9))
                          .withValues(alpha: 0.45),
                      blurRadius: 12,
                      spreadRadius: 0,
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Tap targets + labels
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    onChanged(TrackingMode.sun);
                  },
                  child: Center(
                    child: AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 200),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: isSun
                            ? Colors.white
                            : Colors.white.withValues(alpha: 0.45),
                        letterSpacing: 0.5,
                      ),
                      child: const Text('☀️  SUN'),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    onChanged(TrackingMode.moon);
                  },
                  child: Center(
                    child: AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 200),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: !isSun
                            ? Colors.white
                            : Colors.white.withValues(alpha: 0.45),
                        letterSpacing: 0.5,
                      ),
                      child: const Text('🌙  MOON'),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
