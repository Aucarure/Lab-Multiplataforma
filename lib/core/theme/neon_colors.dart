import 'package:flutter/material.dart';

class NeonColors {
  NeonColors._();

  // Primary neon accents
  static const Color cyan = Color(0xFF00F0FF);
  static const Color magenta = Color(0xFFFF00FF);
  static const Color purple = Color(0xFF8B5CF6);
  static const Color electricBlue = Color(0xFF3B82F6);
  static const Color neonGreen = Color(0xFF00FF88);
  static const Color neonOrange = Color(0xFFFF6600);

  // Backgrounds
  static const Color bgDark = Color(0xFF05051A);
  static const Color bgMedium = Color(0xFF0C0C28);
  static const Color bgLight = Color(0xFF14143A);

  // Glass surfaces
  static const Color glassFill = Color(0x0DFFFFFF);
  static const Color glassBorder = Color(0x26FFFFFF);
  static const Color glassHighlight = Color(0x1AFFFFFF);

  // Text
  static const Color textPrimary = Color(0xFFE0E0FF);
  static const Color textSecondary = Color(0xFF8888BB);
  static const Color textDim = Color(0xFF555577);

  // Button categories
  static const Color btnNumber = Color(0xFF161638);
  static const Color btnOperator = Color(0xFF00243A);
  static const Color btnFunction = Color(0xFF1E0A38);
  static const Color btnEquals = Color(0xFF002A1A);
  static const Color btnClear = Color(0xFF2A1000);

  /// Glow shadow for a given color
  static List<BoxShadow> glow(Color color, {double intensity = 0.5, double blur = 12}) {
    return [
      BoxShadow(
        color: color.withValues(alpha: 0.3 * intensity),
        blurRadius: blur,
        spreadRadius: 1,
      ),
      BoxShadow(
        color: color.withValues(alpha: 0.15 * intensity),
        blurRadius: blur * 2,
        spreadRadius: 2,
      ),
    ];
  }
}
