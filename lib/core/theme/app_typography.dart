import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Font families: Orbitron (display) + Manrope (body/UI).
abstract final class AppFonts {
  static const String display = 'Orbitron';
  static const String body = 'Manrope';
}

/// Text styles matched to the Phenotype screen hierarchy.
abstract final class AppTypography {
  static TextTheme get textTheme {
    const display = TextStyle(
      fontFamily: AppFonts.display,
      color: AppColors.onBackground,
      letterSpacing: 1.2,
      height: 1.2,
    );
    const body = TextStyle(
      fontFamily: AppFonts.body,
      color: AppColors.onSurface,
      height: 1.45,
    );

    return TextTheme(
      displayLarge: display.copyWith(
        fontSize: 32,
        fontWeight: FontWeight.w700,
      ),
      displayMedium: display.copyWith(
        fontSize: 24,
        fontWeight: FontWeight.w600,
      ),
      displaySmall: display.copyWith(
        fontSize: 20,
        fontWeight: FontWeight.w600,
      ),
      headlineLarge: display.copyWith(
        fontSize: 22,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.8,
      ),
      headlineMedium: display.copyWith(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.6,
      ),
      headlineSmall: display.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.5,
      ),
      titleLarge: body.copyWith(
        fontSize: 18,
        fontWeight: FontWeight.w700,
      ),
      titleMedium: body.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w600,
      ),
      titleSmall: body.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
      bodyLarge: body.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: AppColors.onSurfaceMuted,
      ),
      bodyMedium: body.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: AppColors.onSurfaceMuted,
      ),
      bodySmall: body.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: AppColors.onSurfaceDim,
      ),
      labelLarge: body.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: AppColors.accentPositive,
      ),
      labelMedium: body.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w500,
      ),
      labelSmall: body.copyWith(
        fontSize: 10,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.4,
      ),
    );
  }

  /// Large gauge center value (e.g. "30%").
  static TextStyle get gaugeValue => const TextStyle(
        fontFamily: AppFonts.body,
        fontSize: 36,
        fontWeight: FontWeight.w700,
        color: AppColors.onBackground,
        height: 1,
      );

  /// App bar / screen title (e.g. "Phenotype").
  static TextStyle get appBarTitle => const TextStyle(
        fontFamily: AppFonts.display,
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: AppColors.onBackground,
        letterSpacing: 1.4,
      );
}
