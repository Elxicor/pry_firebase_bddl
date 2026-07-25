import 'package:flutter/material.dart';

class AppTheme {
  // Paleta de Colores Gamer Neón
  static const Color background = Color(0xFF0D0E15);
  static const Color surface = Color(0xFF161925);
  static const Color cardBg = Color(0xFF1F2334);
  
  static const Color neonCyan = Color(0xFF00F0FF);
  static const Color neonPurple = Color(0xFF9D00FF);
  static const Color neonPink = Color(0xFFFF007A);
  static const Color neonGreen = Color(0xFF00FF66);
  static const Color neonYellow = Color(0xFFFFE600);

  static const Color textPrimary = Color(0xFFF0F4F8);
  static const Color textSecondary = Color(0xFF8E99B0);

  static ThemeData get gamerTheme {
    return ThemeData.dark().copyWith(
      scaffoldBackgroundColor: background,
      primaryColor: neonCyan,
      cardColor: cardBg,
      colorScheme: const ColorScheme.dark(
        primary: neonCyan,
        secondary: neonPurple,
        surface: surface,
        error: neonPink,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: surface,
        elevation: 4.0,
        shadowColor: neonPurple,
        centerTitle: true,
        iconTheme: IconThemeData(color: neonCyan),
        titleTextStyle: TextStyle(
          color: textPrimary,
          fontSize: 20.0,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.2,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: cardBg,
        hintStyle: const TextStyle(color: textSecondary, fontSize: 14.0),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30.0),
          borderSide: BorderSide(color: neonPurple.withValues(alpha: 0.5), width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30.0),
          borderSide: const BorderSide(color: neonCyan, width: 2.0),
        ),
      ),
    );
  }

  // Sombra Neón personalizada
  static List<BoxShadow> neonGlow(Color color, {double blur = 10.0, double spread = 1.0}) {
    return [
      BoxShadow(
        color: color.withValues(alpha: 0.6),
        blurRadius: blur,
        spreadRadius: spread,
      ),
    ];
  }
}
