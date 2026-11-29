import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class PlagroColors {
  // Executive Dark & Gold Palette
  static const Color midnightNavy = Color(0xFF0B1120);
  static const Color deepSlate = Color(0xFF131C31);
  static const Color royalGold = Color(0xFFD4AF37);
  static const Color burnishedGold = Color(0xFFB59020);
  static const Color softGoldTint = Color(0xFFFDF8E7);

  // Reading & Surface Colors
  static const Color alabaster = Color(0xFFF8FAFC);
  static const Color pureWhite = Color(0xFFFFFFFF);
  static const Color borderGray = Color(0xFFE2E8F0);
  static const Color charcoalText = Color(0xFF0F172A);
  static const Color mutedText = Color(0xFF475569);
  static const Color liveCrimson = Color(0xFFDC2626);
}

class PlagroTheme {
  static ThemeData get lightTheme {
    final baseTextTheme = GoogleFonts.plusJakartaSansTextTheme();

    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: PlagroColors.alabaster,
      primaryColor: PlagroColors.midnightNavy,
      colorScheme: const ColorScheme.light(
        primary: PlagroColors.midnightNavy,
        secondary: PlagroColors.royalGold,
        surface: PlagroColors.pureWhite,
        onPrimary: PlagroColors.pureWhite,
        onSecondary: PlagroColors.midnightNavy,
        onSurface: PlagroColors.charcoalText,
      ),
      textTheme: baseTextTheme.copyWith(
        displayLarge: GoogleFonts.cinzel(
          fontSize: 48,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.2,
          color: PlagroColors.pureWhite,
          height: 1.15,
        ),
        displayMedium: GoogleFonts.playfairDisplay(
          fontSize: 36,
          fontWeight: FontWeight.w700,
          color: PlagroColors.midnightNavy,
          height: 1.2,
        ),
        headlineMedium: GoogleFonts.playfairDisplay(
          fontSize: 26,
          fontWeight: FontWeight.w700,
          color: PlagroColors.midnightNavy,
        ),
        titleLarge: GoogleFonts.plusJakartaSans(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: PlagroColors.charcoalText,
        ),
        bodyLarge: GoogleFonts.plusJakartaSans(
          fontSize: 16,
          color: PlagroColors.charcoalText,
          height: 1.65,
        ),
        bodyMedium: GoogleFonts.plusJakartaSans(
          fontSize: 14,
          color: PlagroColors.mutedText,
          height: 1.55,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: PlagroColors.royalGold,
          foregroundColor: PlagroColors.midnightNavy,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 18),
          textStyle: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.8,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(6),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: PlagroColors.pureWhite,
          side: const BorderSide(color: PlagroColors.royalGold, width: 1.5),
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 18),
          textStyle: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.8,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(6),
          ),
        ),
      ),
      cardTheme: CardThemeData(
        color: PlagroColors.pureWhite,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: const BorderSide(color: PlagroColors.borderGray),
        ),
      ),
    );
  }
}