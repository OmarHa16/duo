import 'package:duo/core/theme/duo_colors.dart';
import 'package:duo/core/theme/duo_typography.dart';
import 'package:flutter/material.dart';

/// Shared shape constants from spec Â§3: cards 20, buttons 16, chips 999.
abstract final class DuoShapes {
  /// Card corner radius.
  static const double cardRadius = 20;

  /// Button corner radius.
  static const double buttonRadius = 16;

  /// Minimum tappable size (accessibility, spec Â§3).
  static const double minTapTarget = 48;
}

/// Light theme (Material 3).
ThemeData duoLightTheme({String languageCode = 'en'}) {
  const scheme = ColorScheme.light(
    primary: DuoColors.primary,
    secondary: DuoColors.secondary,
    onSecondary: DuoColors.surface,
    tertiary: DuoColors.accent,
    onSurface: DuoColors.primary,
    onSurfaceVariant: DuoColors.muted,
    error: DuoColors.error,
  );
  return _buildTheme(
    scheme: scheme,
    background: DuoColors.background,
    languageCode: languageCode,
  );
}

/// Dark theme (Material 3).
ThemeData duoDarkTheme({String languageCode = 'en'}) {
  const scheme = ColorScheme.dark(
    primary: DuoColors.darkPrimary,
    onPrimary: DuoColors.darkBackground,
    secondary: DuoColors.darkSecondary,
    onSecondary: DuoColors.darkBackground,
    tertiary: DuoColors.accent,
    surface: DuoColors.darkSurface,
    onSurface: DuoColors.darkOnSurface,
    onSurfaceVariant: DuoColors.darkMuted,
    error: DuoColors.error,
  );
  return _buildTheme(
    scheme: scheme,
    background: DuoColors.darkBackground,
    languageCode: languageCode,
  );
}

ThemeData _buildTheme({
  required ColorScheme scheme,
  required Color background,
  required String languageCode,
}) {
  final shape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(DuoShapes.buttonRadius),
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: background,
    textTheme: duoTextTheme(
      color: scheme.onSurface,
      languageCode: languageCode,
    ),
    cardTheme: CardThemeData(
      color: scheme.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(DuoShapes.cardRadius),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(DuoShapes.minTapTarget, DuoShapes.minTapTarget),
        shape: shape,
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        minimumSize: const Size(DuoShapes.minTapTarget, DuoShapes.minTapTarget),
        shape: shape,
      ),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      foregroundColor: scheme.onSurface,
    ),
  );
}
