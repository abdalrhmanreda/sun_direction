import 'package:flutter/material.dart';

/// A glassmorphism-style card displaying a single labelled metric.
/// Pass [isDark] = false for the light (sun-mode) variant.
class InfoCard extends StatelessWidget {
  const InfoCard({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.iconColor = const Color(0xFFFFD700),
    this.isDark = true,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color iconColor;

  /// true  → dark glass card (moon mode)
  /// false → light frosted card (sun mode)
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final bg = isDark
        ? const Color(0xFF0D1B2A).withValues(alpha: 0.75)
        : Colors.white.withValues(alpha: 0.80);
    final border = isDark
        ? const Color(0xFF2A5298).withValues(alpha: 0.45)
        : iconColor.withValues(alpha: 0.35);
    final shadow = isDark
        ? Colors.black.withValues(alpha: 0.35)
        : Colors.black.withValues(alpha: 0.10);
    final valueColor = isDark ? Colors.white : const Color(0xFF0D2137);
    final labelColor = isDark
        ? const Color(0xFF8AB4D4).withValues(alpha: 0.9)
        : const Color(0xFF546E7A);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border, width: 1),
        boxShadow: [
          BoxShadow(color: shadow, blurRadius: 12, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: iconColor, size: 20),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              color: valueColor,
              fontSize: 17,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              color: labelColor,
              fontSize: 10,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.8,
            ),
          ),
        ],
      ),
    );
  }
}
