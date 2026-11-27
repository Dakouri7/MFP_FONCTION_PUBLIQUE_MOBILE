
import 'package:flutter/material.dart';

class AppTheme {
  // Couleurs principales de l'application
  static const Color primaryGreen = Color(0xFF008751);
  static const Color accentOrange = Color(0xFFF77F00);

  // Couleurs de fond et de surface
  static const Color surfaceBg = Color(0xFFF5F7FA);
  static const Color cardWhite = Colors.white;

  // Couleurs des textes
  static const Color textDark = Color(0xFF1A202C);
  static const Color textMuted = Color(0xFF64748B);

  // Thème clair de l'application
  static ThemeData get lightTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: primaryGreen,
      primary: primaryGreen,
      secondary: accentOrange,
      surface: surfaceBg,
      brightness: Brightness.light,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: surfaceBg,

      // Barre d'application
      appBarTheme: const AppBarTheme(
        backgroundColor: primaryGreen,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
      ),

      // Apparence des cartes
      cardTheme: CardThemeData(
        color: cardWhite,
        elevation: 1.5,
        shadowColor: Colors.black.withValues(alpha: 0.06),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),

      // Styles des textes
      textTheme: const TextTheme(
        titleLarge: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: textDark,
        ),
        titleMedium: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: textDark,
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          color: textMuted,
          height: 1.4,
        ),
      ),
    );
  }
}
