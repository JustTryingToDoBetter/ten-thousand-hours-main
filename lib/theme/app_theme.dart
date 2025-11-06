import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static final ThemeData darkTheme = ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: const Color(0xFF121212), // Very dark grey
    colorScheme: const ColorScheme.dark(
      primary: Color(0xFF00FFFF), // Neon Cyan/Aqua
      secondary: Color(0xFF9A4CFF), // Neon Purple/Magenta
      background: Color(0xFF121212),
      surface: Color(0xFF1E1E1E), // Slightly lighter dark for cards
      onPrimary: Colors.black,
      onSecondary: Colors.white,
      onBackground: Colors.white,
      onSurface: Colors.white,
    ),
    useMaterial3: true,
    // Typography: Inter for body, Poppins for headlines
    textTheme: TextTheme(
      displayLarge: GoogleFonts.poppins(
          fontSize: 57, fontWeight: FontWeight.bold, color: Colors.white),
      headlineLarge: GoogleFonts.poppins(
          fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white),
      titleLarge: GoogleFonts.poppins(
          fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
      bodyMedium: GoogleFonts.inter(fontSize: 14, color: Colors.white.withOpacity(0.8)),
      labelLarge: GoogleFonts.inter(
          fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF00FFFF), // Neon Cyan
        foregroundColor: Colors.black, // Black text on button
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(30.0),
        ),
        textStyle: GoogleFonts.inter(
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
    ),
  );
}