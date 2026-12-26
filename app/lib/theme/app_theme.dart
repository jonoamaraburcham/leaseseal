import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class LeaseSealColors {
  static const obsidian = Color(0xFF0F172A);
  static const midnight = Color(0xFF1E293B);
  static const alabaster = Color(0xFFF8F6F1);
  static const cardWhite = Color(0xFFFFFFFF);
  static const sandBorder = Color(0xFFE4DED2);
  static const subtleBg = Color(0xFFF1EDE4);

  static const waxRed = Color(0xFFC84B31);
  static const waxRedLight = Color(0xFFFCEBE7);
  static const emerald = Color(0xFF0F766E);
  static const emeraldLight = Color(0xFFE6F4F1);
  static const amber = Color(0xFFD97706);
  static const amberLight = Color(0xFFFEF3C7);
  static const crimson = Color(0xFFB91C1C);
  static const crimsonLight = Color(0xFFFEE2E2);

  static const textPrimary = Color(0xFF0F172A);
  static const textSecondary = Color(0xFF475569);
  static const textMuted = Color(0xFF64748B);
}

class LeaseSealTheme {
  static ThemeData build() {
    final baseText = GoogleFonts.plusJakartaSansTextTheme();

    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: LeaseSealColors.alabaster,
      colorScheme: ColorScheme.fromSeed(
        seedColor: LeaseSealColors.waxRed,
        primary: LeaseSealColors.obsidian,
        secondary: LeaseSealColors.waxRed,
        tertiary: LeaseSealColors.emerald,
        surface: LeaseSealColors.cardWhite,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: LeaseSealColors.textPrimary,
      ),
      textTheme: baseText.copyWith(
        displaySmall: GoogleFonts.fraunces(
          fontSize: 28,
          fontWeight: FontWeight.w700,
          color: LeaseSealColors.textPrimary,
          letterSpacing: -0.6,
        ),
        headlineMedium: GoogleFonts.fraunces(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: LeaseSealColors.textPrimary,
          letterSpacing: -0.4,
        ),
        headlineSmall: GoogleFonts.fraunces(
          fontSize: 19,
          fontWeight: FontWeight.w600,
          color: LeaseSealColors.textPrimary,
        ),
        titleMedium: GoogleFonts.plusJakartaSans(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: LeaseSealColors.textPrimary,
        ),
        bodyMedium: GoogleFonts.plusJakartaSans(
          fontSize: 14,
          height: 1.45,
          color: LeaseSealColors.textSecondary,
        ),
        labelLarge: GoogleFonts.plusJakartaSans(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.1,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: LeaseSealColors.alabaster,
        foregroundColor: LeaseSealColors.obsidian,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.fraunces(
          fontSize: 21,
          fontWeight: FontWeight.w700,
          color: LeaseSealColors.obsidian,
        ),
      ),
      cardTheme: CardThemeData(
        color: LeaseSealColors.cardWhite,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: LeaseSealColors.sandBorder, width: 1),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: LeaseSealColors.obsidian,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w700,
            fontSize: 14.5,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: LeaseSealColors.obsidian,
          side: const BorderSide(color: LeaseSealColors.sandBorder, width: 1.2),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w700,
            fontSize: 14,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: LeaseSealColors.cardWhite,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: LeaseSealColors.sandBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: LeaseSealColors.sandBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: LeaseSealColors.obsidian, width: 1.6),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: LeaseSealColors.cardWhite,
        indicatorColor: LeaseSealColors.waxRedLight,
        surfaceTintColor: Colors.transparent,
        height: 68,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return GoogleFonts.plusJakartaSans(
            fontSize: 11.5,
            fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
            color: selected ? LeaseSealColors.waxRed : LeaseSealColors.textMuted,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? LeaseSealColors.waxRed : LeaseSealColors.textMuted,
            size: 22,
          );
        }),
      ),
    );
  }

  static TextStyle mono({double size = 12, Color? color, FontWeight weight = FontWeight.w600}) {
    return GoogleFonts.jetBrainsMono(
      fontSize: size,
      fontWeight: weight,
      color: color ?? LeaseSealColors.textSecondary,
    );
  }
}
