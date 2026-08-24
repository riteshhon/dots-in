/// Spacing & radius tokens for Phenotype layouts.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double section = 28;
  static const double screen = 16;

  static const double radiusSm = 8;
  static const double radiusMd = 12;
  static const double radiusLg = 16;
  static const double radiusXl = 20;
  static const double radiusPill = 40;
}

/// Motion durations matched to purposeful UI feedback.
abstract final class AppMotion {
  static const Duration fast = Duration(milliseconds: 220);
  static const Duration medium = Duration(milliseconds: 420);
  static const Duration slow = Duration(milliseconds: 720);
  static const Duration breathe = Duration(milliseconds: 2800);
  static const Duration float = Duration(milliseconds: 4200);
  static const Duration ringSpin = Duration(milliseconds: 12000);
}
