import 'package:flutter/material.dart';

/// Extra colours used by the home design that don't map to a ColorScheme slot.
abstract class AppColors {
  static const activeBg = Color(0xFF123D27);
  static const activeText = Color(0xFF7FD6A0);
  static const amber = Color(0xFFE8C48A);
}

abstract class AppTheme {
  static const _darkScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFFA8C7FA),
    onPrimary: Color(0xFF062E6F),
    primaryContainer: Color(0xFF1E4B7B),
    onPrimaryContainer: Color(0xFFD6E3FF),
    secondary: Color(0xFFFFB4A8),
    onSecondary: Color(0xFF3B0D08),
    secondaryContainer: Color(0xFF2A2D35),
    onSecondaryContainer: Color(0xFFE6E7EB),
    tertiary: Color(0xFFE8C48A),
    onTertiary: Color(0xFF3A2A05),
    tertiaryContainer: Color(0xFF3A2F14),
    onTertiaryContainer: Color(0xFFF3DDB0),
    error: Color(0xFFFFB4AB),
    onError: Color(0xFF690005),
    errorContainer: Color(0xFF3D1D20),
    onErrorContainer: Color(0xFFFFDAD6),
    surface: Color(0xFF101217),
    onSurface: Color(0xFFE6E7EB),
    onSurfaceVariant: Color(0xFFA9ADB5),
    outline: Color(0xFF6F737B),
    outlineVariant: Color(0xFF2E3138),
    surfaceContainerLowest: Color(0xFF0B0C10),
    surfaceContainerLow: Color(0xFF14161B),
    surfaceContainer: Color(0xFF181A20),
    surfaceContainerHigh: Color(0xFF1B1D23),
    surfaceContainerHighest: Color(0xFF24262D),
    inverseSurface: Color(0xFFE6E7EB),
    onInverseSurface: Color(0xFF101217),
    inversePrimary: Color(0xFF1E4B7B),
    shadow: Colors.black,
    scrim: Colors.black,
  );

  static ThemeData dark = _build(_darkScheme);
  static ThemeData light = _build(ColorScheme.fromSeed(seedColor: const Color(0xFF1E4B7B)));

  static ThemeData _build(ColorScheme s) {
    const pill = StadiumBorder();
    return ThemeData(
      useMaterial3: true,
      colorScheme: s,
      scaffoldBackgroundColor: s.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: s.surface,
        foregroundColor: s.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(color: s.onSurface, fontSize: 20, fontWeight: FontWeight.w700),
      ),
      cardTheme: CardThemeData(
        color: s.surfaceContainerHigh,
        elevation: 0,
        margin: const EdgeInsets.only(bottom: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape: pill,
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 48),
          shape: pill,
          foregroundColor: s.primary,
          side: BorderSide(color: s.outline),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: s.primary, textStyle: const TextStyle(fontWeight: FontWeight.w600)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: s.surfaceContainerHigh,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: s.primary, width: 2)),
        errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: s.error)),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: s.surfaceContainerHigh,
        side: BorderSide.none,
        shape: pill,
        labelStyle: TextStyle(color: s.onSurface),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          selectedBackgroundColor: s.primaryContainer,
          selectedForegroundColor: s.onPrimaryContainer,
          side: BorderSide(color: s.outlineVariant),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: s.surfaceContainerHigh,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      snackBarTheme: SnackBarThemeData(behavior: SnackBarBehavior.floating, backgroundColor: s.surfaceContainerHighest),
      dividerTheme: DividerThemeData(color: s.outlineVariant, space: 1),
    );
  }
}
