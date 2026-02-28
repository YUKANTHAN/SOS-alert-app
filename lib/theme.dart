// lib/theme.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class MyAppTheme {
  // Primary brand colors - Premium Crimson and Sunset Gold
  static const Color primary = Color(0xFFE85D5D);
  static const Color primaryDark = Color(0xFFC13E3E);
  static const Color secondary = Color(0xFFFFB366);
  static const Color background = Color(0xFF0F0F0F); // Deeper dark for premium feel
  static const Color surface = Color(0xFF1E1E1E);
  static const Color cardBg = Color(0xFF252525);
  
  // Luxury Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, Color(0xFFFF7575)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient darkGradient = LinearGradient(
    colors: [Color(0xFF2A2A2A), Color(0xFF121212)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  // Advanced Glassmorphism
  static BoxDecoration glassmorphism({
    double borderRadius = 16, 
    double blurSigma = 15,
    Color? color,
  }) {
    return BoxDecoration(
      color: color ?? Colors.white.withOpacity(0.05),
      borderRadius: BorderRadius.circular(borderRadius),
      border: Border.all(
        color: Colors.white.withOpacity(0.1), 
        width: 1.5
      ),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.3),
          blurRadius: blurSigma,
          offset: const Offset(0, 8),
        ),
      ],
    );
  }

  // Premium Neumorphic-style shadow
  static List<BoxShadow> softShadow = [
    BoxShadow(
      color: Colors.black.withOpacity(0.5),
      blurRadius: 20,
      offset: const Offset(0, 10),
    ),
  ];

  static ThemeData darkTheme() {
    return ThemeData(
      brightness: Brightness.dark,
      primaryColor: primary,
      scaffoldBackgroundColor: background,
      colorScheme: const ColorScheme.dark(
        primary: primary,
        secondary: secondary,
        surface: surface,
        onSurface: Colors.white,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.outfit(
          color: Colors.white, 
          fontSize: 22, 
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
        ),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: primary,
        thumbColor: primary,
        overlayColor: primary.withOpacity(0.2),
        trackHeight: 4,
      ),
      textTheme: GoogleFonts.outfitTextTheme(
        ThemeData.dark().textTheme,
      ).apply(bodyColor: Colors.white, displayColor: Colors.white),
      useMaterial3: true,
    );
  }
}
