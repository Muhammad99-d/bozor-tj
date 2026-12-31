import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class BozorColors {
  // Light
  static const lightBg = Color(0xFFFFFFFF);
  static const lightSurface = Color(0xFFF3F5F4);
  static const lightText = Color(0xFF17201C);
  static const lightTextSecondary = Color(0xFF5F6B65);
  static const lightAccent = Color(0xFFF28C28);
  static const lightSafety = Color(0xFF137A52);

  // Dark
  static const darkBg = Color(0xFF101412);
  static const darkSurface = Color(0xFF1B211E);
  static const darkText = Color(0xFFEEF2F0);
  static const darkTextSecondary = Color(0xFF9BA8A1);
  static const darkAccent = Color(0xFFFF9F43);
  static const darkSafety = Color(0xFF4CC38A);

  // Text on apricot buttons is ALWAYS dark
  static const onAccent = Color(0xFF17201C);
  static const danger = Color(0xFFD93838);
}

class BozorSpacing {
  static const double s4 = 4;
  static const double s8 = 8;
  static const double s12 = 12;
  static const double s16 = 16;
  static const double s24 = 24;
  static const double cardRadius = 12;
  static const double pillRadius = 999;
  static const double minTouch = 48;
}

class BozorTheme {
  static TextTheme _textTheme(Color primary, Color secondary) {
    final base = GoogleFonts.interTextTheme();
    return base.copyWith(
      headlineSmall: GoogleFonts.inter(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        color: primary,
        height: 1.25,
      ),
      titleLarge: GoogleFonts.inter(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: primary,
        height: 1.25,
      ),
      bodyLarge: GoogleFonts.inter(
        fontSize: 15,
        fontWeight: FontWeight.w400,
        color: primary,
        height: 1.4,
      ),
      bodyMedium: GoogleFonts.inter(
        fontSize: 15,
        fontWeight: FontWeight.w400,
        color: primary,
      ),
      bodySmall: GoogleFonts.inter(
        fontSize: 13,
        fontWeight: FontWeight.w400,
        color: secondary,
      ),
      labelLarge: GoogleFonts.inter(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: BozorColors.onAccent,
      ),
    );
  }

  static ThemeData light() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: BozorColors.lightBg,
      colorScheme: const ColorScheme.light(
        surface: BozorColors.lightBg,
        surfaceContainerHighest: BozorColors.lightSurface,
        primary: BozorColors.lightAccent,
        onPrimary: BozorColors.onAccent,
        secondary: BozorColors.lightSafety,
        onSurface: BozorColors.lightText,
        onSurfaceVariant: BozorColors.lightTextSecondary,
      ),
      textTheme: _textTheme(BozorColors.lightText, BozorColors.lightTextSecondary),
      appBarTheme: const AppBarTheme(
        backgroundColor: BozorColors.lightBg,
        foregroundColor: BozorColors.lightText,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: BozorColors.lightSurface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(BozorSpacing.cardRadius),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: BozorColors.lightAccent,
          foregroundColor: BozorColors.onAccent,
          minimumSize: const Size(BozorSpacing.minTouch, BozorSpacing.minTouch),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(BozorSpacing.pillRadius),
          ),
        ),
      ),
    );
  }

  static ThemeData dark() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: BozorColors.darkBg,
      colorScheme: const ColorScheme.dark(
        surface: BozorColors.darkBg,
        surfaceContainerHighest: BozorColors.darkSurface,
        primary: BozorColors.darkAccent,
        onPrimary: BozorColors.onAccent,
        secondary: BozorColors.darkSafety,
        onSurface: BozorColors.darkText,
        onSurfaceVariant: BozorColors.darkTextSecondary,
      ),
      textTheme: _textTheme(BozorColors.darkText, BozorColors.darkTextSecondary),
      appBarTheme: const AppBarTheme(
        backgroundColor: BozorColors.darkBg,
        foregroundColor: BozorColors.darkText,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: BozorColors.darkSurface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(BozorSpacing.cardRadius),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: BozorColors.darkAccent,
          foregroundColor: BozorColors.onAccent,
          minimumSize: const Size(BozorSpacing.minTouch, BozorSpacing.minTouch),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(BozorSpacing.pillRadius),
          ),
        ),
      ),
    );
  }
}
