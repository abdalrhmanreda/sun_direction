import 'package:flutter/material.dart';

/// Compact banner showing the next solar event with a live countdown.
///
/// Guards against apsl_sun_calc returning astronomically large DateTime
/// values: any computed difference > 48 h is treated as "unavailable".
class NextEventBanner extends StatelessWidget {
  final DateTime sunrise;
  final DateTime sunset;

  const NextEventBanner({
    super.key,
    required this.sunrise,
    required this.sunset,
  });

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();

    final String label;
    final Duration diff;
    final IconData icon;
    final Color color;

    if (now.isBefore(sunrise)) {
      label = 'Sunrise in';
      diff = sunrise.difference(now);
      icon = Icons.wb_twilight_rounded;
      color = const Color(0xFFFF9500);
    } else if (now.isBefore(sunset)) {
      label = 'Sunset in';
      diff = sunset.difference(now);
      icon = Icons.nights_stay_rounded;
      color = const Color(0xFFFF6B6B);
    } else {
      // After sunset — approximate tomorrow's sunrise as sunrise + 24 h.
      final tomorrowSunrise = sunrise.add(const Duration(hours: 24));
      label = 'Sunrise in';
      diff = tomorrowSunrise.difference(now);
      icon = Icons.wb_twilight_rounded;
      color = const Color(0xFFFF9500);
    }

    // Sanity guard: if the library returned a bad date the diff might be
    // millions of hours. Cap at 48 h and show '—' instead.
    final isSane = diff.inHours >= 0 && diff.inHours < 48;
    if (!isSane) return const SizedBox.shrink();

    final h = diff.inHours;
    final m = diff.inMinutes.remainder(60);
    final timeStr = h > 0 ? '${h}h ${m}m' : '${m}m';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: color.withValues(alpha: 0.4), width: 1),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.15),
            blurRadius: 10,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 15),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: color.withValues(alpha: 0.85),
              fontSize: 12,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(width: 5),
          Text(
            timeStr,
            style: TextStyle(
              color: color,
              fontSize: 14,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}
