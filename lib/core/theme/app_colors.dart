import 'package:flutter/material.dart';

/// Design tokens from the Phenotype / organ overview UI.
abstract final class AppColors {
  // Backgrounds
  static const Color background = Color(0xFF000000);
  static const Color backgroundBurgundy = Color(0xFF1A0505);
  static const Color backgroundElevated = Color(0xFF120808);
  static const Color surface = Color(0xFF0D0A0A);
  static const Color surfaceGlass = Color(0xCC0A0505);

  // Brand / organ red
  static const Color primary = Color(0xFFE10600);
  static const Color primaryDark = Color(0xFF8B0000);
  static const Color primaryGlow = Color(0xFFFF1A1A);
  static const Color gaugeTrack = Color(0xFF3A0A0A);

  // Accents
  static const Color accentPositive = Color(0xFFA2FF00);
  static const Color accentHolo = Color(0xFF00F2FF);
  static const Color accentWarning = Color(0xFFE07A3D);

  // Text / icons
  static const Color onBackground = Color(0xFFFFFFFF);
  static const Color onSurface = Color(0xFFFFFFFF);
  static const Color onSurfaceMuted = Color(0xFFCCCCCC);
  static const Color onSurfaceDim = Color(0xFF999999);
  static const Color outline = Color(0x33FFFFFF);

  /// Dark [ColorScheme] wired to the Phenotype palette.
  static ColorScheme get colorScheme => const ColorScheme(
        brightness: Brightness.dark,
        primary: primary,
        onPrimary: onBackground,
        primaryContainer: primaryDark,
        onPrimaryContainer: onBackground,
        secondary: accentPositive,
        onSecondary: background,
        secondaryContainer: Color(0xFF1A2E00),
        onSecondaryContainer: accentPositive,
        tertiary: accentHolo,
        onTertiary: background,
        tertiaryContainer: Color(0xFF003840),
        onTertiaryContainer: accentHolo,
        error: accentWarning,
        onError: onBackground,
        errorContainer: Color(0xFF3D1A0A),
        onErrorContainer: accentWarning,
        surface: surface,
        onSurface: onSurface,
        surfaceContainerHighest: backgroundElevated,
        onSurfaceVariant: onSurfaceMuted,
        outline: outline,
        outlineVariant: Color(0x22FFFFFF),
        shadow: background,
        scrim: background,
        inverseSurface: onBackground,
        onInverseSurface: background,
        inversePrimary: primaryGlow,
      );
}
