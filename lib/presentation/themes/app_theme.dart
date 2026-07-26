import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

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

  static const List<Color> neonPalette = [
    Color(0xFF00F0FF), // neonCyan
    Color(0xFF9D00FF), // neonPurple
    Color(0xFFFF007A), // neonPink
    Color(0xFF00FF66), // neonGreen
    Color(0xFFFFE600), // neonYellow
    Color(0xFFFF5E00), // neonOrange
    Color(0xFF00FFCC), // neonMint
    Color(0xFFFF00FF), // magenta
    Color(0xFFBFFF00), // lime
    Color(0xFF7DF9FF), // electricBlue
    Color(0xFFDF00FF), // phlox
    Color(0xFFFF3300), // scarlet
  ];

  static const Color textPrimary = Color(0xFFF0F4F8);
  static const Color textSecondary = Color(0xFF8E99B0);

  static Color getColorForUser(String username) {
    if (username.isEmpty) return neonCyan;
    
    // Mejor algoritmo de Hash para distribuir mejor los colores y evitar 
    // colisiones comunes en nombres como Erick, Danna, Player 2, etc.
    int hash = 5381;
    for (int i = 0; i < username.length; i++) {
      hash = ((hash << 5) + hash) + username.codeUnitAt(i); // djb2
    }
    // Añadimos la longitud multiplicada por un primo para mayor dispersión
    hash = hash ^ (username.length * 31337); 
    
    final index = hash.abs() % neonPalette.length;
    return neonPalette[index];
  }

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
      appBarTheme: AppBarTheme(
        backgroundColor: surface,
        elevation: 4.0,
        shadowColor: neonPurple,
        centerTitle: true,
        iconTheme: const IconThemeData(color: neonCyan),
        titleTextStyle: GoogleFonts.rajdhani(
          color: textPrimary,
          fontSize: 22.0,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.5,
        ),
      ),
      textTheme: TextTheme(
        bodyLarge: GoogleFonts.inter(color: textPrimary, fontSize: 16),
        bodyMedium: GoogleFonts.inter(color: textPrimary, fontSize: 14),
        titleLarge: GoogleFonts.orbitron(color: textPrimary, fontWeight: FontWeight.bold),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: cardBg,
        hintStyle: GoogleFonts.inter(color: textSecondary, fontSize: 14.0),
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
