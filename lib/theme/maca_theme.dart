import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class MacaColors {
  static const Color obsidian = Color(0xFF0B0A10);
  static const Color midnightIndigo = Color(0xFF151324);
  static const Color deepSurface = Color(0xFF1A172B);
  static const Color crimsonCoral = Color(0xFFFF3B6B);
  static const Color twilightViolet = Color(0xFF7C3AED);
  static const Color amberGold = Color(0xFFF59E0B);
  static const Color mintPulse = Color(0xFF2DD4BF);
  static const Color iceWhite = Color(0xFFF8FAFC);
  static const Color mutedText = Color(0xFF94A3B8);
}

class MacaTheme {
  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: MacaColors.obsidian,
      canvasColor: MacaColors.obsidian,
      colorScheme: const ColorScheme.dark(
        primary: MacaColors.crimsonCoral,
        secondary: MacaColors.twilightViolet,
        surface: MacaColors.midnightIndigo,
      ),
      textTheme: GoogleFonts.plusJakartaSansTextTheme(
        ThemeData.dark().textTheme,
      ).apply(
        bodyColor: MacaColors.iceWhite,
        displayColor: MacaColors.iceWhite,
      ),
      useMaterial3: true,
    );
  }
}
