import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'neon_colors.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get dark {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: NeonColors.bgDark,
      colorScheme: const ColorScheme.dark(
        primary: NeonColors.cyan,
        secondary: NeonColors.magenta,
        surface: NeonColors.bgMedium,
        error: NeonColors.neonOrange,
      ),
      textTheme: GoogleFonts.spaceGroteskTextTheme(
        const TextTheme(
          displayLarge: TextStyle(color: NeonColors.textPrimary, fontWeight: FontWeight.w300),
          displayMedium: TextStyle(color: NeonColors.textPrimary, fontWeight: FontWeight.w300),
          displaySmall: TextStyle(color: NeonColors.textPrimary, fontWeight: FontWeight.w400),
          headlineMedium: TextStyle(color: NeonColors.textPrimary),
          bodyLarge: TextStyle(color: NeonColors.textPrimary),
          bodyMedium: TextStyle(color: NeonColors.textSecondary),
          labelLarge: TextStyle(color: NeonColors.textPrimary, fontWeight: FontWeight.w600),
        ),
      ),
      useMaterial3: true,
    );
  }
}
