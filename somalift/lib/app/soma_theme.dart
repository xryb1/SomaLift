import 'package:flutter/material.dart';

/// All color tokens for SomaLift.
/// Void Space dark palette + Pearl Minimal light palette.
/// Named by role, not by appearance — avoids hardcoding per HIG color.md.
class SomaColors {
  SomaColors._();

  // ── Dark (Void Space) ──────────────────────────────────────────────────
  static const Color darkBackground = Color(0xFF0D1117);
  static const Color darkSurface = Color(0xFF161B22);
  static const Color darkBorder = Color(0xFF21262D);
  static const Color darkBorderSubtle = Color(0xFF30363D);
  static const Color darkOnSurface = Color(0xFFC9D1D9);
  static const Color darkOnBackground = Color(0xFFF0F6FC);
  static const Color darkMuted = Color(0xFF8B949E);
  static const Color darkAccent = Color(0xFF58A6FF);
  static const Color darkAccentFg = Color(0xFF0D1117);
  static const Color darkPositive = Color(0xFF56D364);
  static const Color darkWarning = Color(0xFFE3B341);
  static const Color darkDanger = Color(0xFFF78166);
  static const Color darkInputBg = Color(0xFF0D1117);

  // ── Light (Pearl Minimal) ──────────────────────────────────────────────
  static const Color lightBackground = Color(0xFFF8F9FA);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightBorder = Color(0xFFE5E7EB);
  static const Color lightBorderSubtle = Color(0xFFD1D5DB);
  static const Color lightOnSurface = Color(0xFF212529);
  static const Color lightOnBackground = Color(0xFF111827);
  static const Color lightMuted = Color(0xFF6B7280);
  static const Color lightAccent = Color(0xFF0066CC);
  static const Color lightAccentFg = Color(0xFFFFFFFF);
  static const Color lightPositive = Color(0xFF16A34A);
  static const Color lightWarning = Color(0xFFD97706);
  static const Color lightDanger = Color(0xFFDC2626);
  static const Color lightInputBg = Color(0xFFFFFFFF);
}

/// Builds the dark ThemeData for SomaLift (Void Space palette).
ThemeData buildDarkTheme() {
  const accent = SomaColors.darkAccent;
  const bg = SomaColors.darkBackground;
  const surface = SomaColors.darkSurface;
  const ink = SomaColors.darkOnSurface;
  const muted = SomaColors.darkMuted;
  const border = SomaColors.darkBorder;

  return ThemeData(
    brightness: Brightness.dark,
    useMaterial3: true,
    scaffoldBackgroundColor: bg,
    colorScheme: const ColorScheme.dark(
      primary: accent,
      onPrimary: SomaColors.darkAccentFg,
      surface: surface,
      onSurface: ink,
      outline: border,
      error: SomaColors.darkDanger,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: bg,
      foregroundColor: SomaColors.darkOnBackground,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      shape: Border(bottom: BorderSide(color: border)),
      titleTextStyle: TextStyle(
        color: SomaColors.darkOnBackground,
        fontSize: 17,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
      ),
    ),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: bg,
      elevation: 0,
      shadowColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      indicatorColor: SomaColors.darkSurface,
      iconTheme: WidgetStatePropertyAll(IconThemeData(color: muted, size: 22)),
      labelTextStyle: WidgetStatePropertyAll(
        TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: muted),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: surface,
        foregroundColor: ink,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(4),
          side: const BorderSide(color: border),
        ),
        textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: SomaColors.darkInputBg,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(4),
        borderSide: const BorderSide(color: border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(4),
        borderSide: const BorderSide(color: border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(4),
        borderSide: const BorderSide(color: accent),
      ),
      hintStyle: const TextStyle(color: muted, fontSize: 14),
      labelStyle: const TextStyle(
        color: muted,
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.5,
      ),
    ),
    textTheme: const TextTheme(
      headlineMedium: TextStyle(
        color: SomaColors.darkOnBackground,
        fontSize: 17,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
      ),
      bodyMedium: TextStyle(color: ink, fontSize: 14),
      bodySmall: TextStyle(color: muted, fontSize: 12),
    ),
    dividerColor: border,
    dividerTheme: const DividerThemeData(color: border, thickness: 1, space: 0),
  );
}

/// Builds the light ThemeData for SomaLift (Pearl Minimal palette).
ThemeData buildLightTheme() {
  const accent = SomaColors.lightAccent;
  const bg = SomaColors.lightBackground;
  const surface = SomaColors.lightSurface;
  const ink = SomaColors.lightOnSurface;
  const muted = SomaColors.lightMuted;
  const border = SomaColors.lightBorder;

  return ThemeData(
    brightness: Brightness.light,
    useMaterial3: true,
    scaffoldBackgroundColor: bg,
    colorScheme: const ColorScheme.light(
      primary: accent,
      onPrimary: SomaColors.lightAccentFg,
      surface: surface,
      onSurface: ink,
      outline: border,
      error: SomaColors.lightDanger,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: surface,
      foregroundColor: SomaColors.lightOnBackground,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      shape: Border(bottom: BorderSide(color: border)),
      titleTextStyle: TextStyle(
        color: SomaColors.lightOnBackground,
        fontSize: 17,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
      ),
    ),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: surface,
      elevation: 0,
      shadowColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      indicatorColor: SomaColors.lightBackground,
      iconTheme: WidgetStatePropertyAll(IconThemeData(color: muted, size: 22)),
      labelTextStyle: WidgetStatePropertyAll(
        TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: muted),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: surface,
        foregroundColor: ink,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(4),
          side: const BorderSide(color: border),
        ),
        textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: SomaColors.lightInputBg,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(4),
        borderSide: const BorderSide(color: border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(4),
        borderSide: const BorderSide(color: border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(4),
        borderSide: const BorderSide(color: accent),
      ),
      hintStyle: const TextStyle(color: muted, fontSize: 14),
      labelStyle: const TextStyle(
        color: muted,
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.5,
      ),
    ),
    textTheme: const TextTheme(
      headlineMedium: TextStyle(
        color: SomaColors.lightOnBackground,
        fontSize: 17,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
      ),
      bodyMedium: TextStyle(color: ink, fontSize: 14),
      bodySmall: TextStyle(color: muted, fontSize: 12),
    ),
    dividerColor: border,
    dividerTheme: const DividerThemeData(color: border, thickness: 1, space: 0),
  );
}
