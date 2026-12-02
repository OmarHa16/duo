import 'package:flutter/material.dart';

/// Font families bundled in `assets/fonts` (see pubspec.yaml).
abstract final class DuoFonts {
  /// Body font.
  static const String body = 'Inter';

  /// Heading and countdown-numeral font.
  static const String display = 'Fraunces';
}

/// Builds the app's text theme from spec Â§3 (Display 48/56 â€¦ Caption 12/16).
///
/// Hindi (`hi`) and Mandarin (`zh`) get extra line height so Devanagari
/// matras and CJK glyphs are not clipped.
TextTheme duoTextTheme({required Color color, required String languageCode}) {
  final boost = (languageCode == 'hi' || languageCode == 'zh') ? 0.12 : 0.0;

  TextStyle style({
    required String family,
    required double size,
    required double lineHeight,
    required FontWeight weight,
  }) {
    return TextStyle(
      fontFamily: family,
      fontSize: size,
      height: (lineHeight + boost * size) / size,
      fontWeight: weight,
      color: color,
      letterSpacing: 0,
    );
  }

  return TextTheme(
    displayLarge: style(
      family: DuoFonts.display,
      size: 48,
      lineHeight: 56,
      weight: FontWeight.w700,
    ),
    headlineLarge: style(
      family: DuoFonts.display,
      size: 32,
      lineHeight: 40,
      weight: FontWeight.w600,
    ),
    headlineMedium: style(
      family: DuoFonts.display,
      size: 24,
      lineHeight: 32,
      weight: FontWeight.w600,
    ),
    bodyLarge: style(
      family: DuoFonts.body,
      size: 16,
      lineHeight: 24,
      weight: FontWeight.w400,
    ),
    bodyMedium: style(
      family: DuoFonts.body,
      size: 14,
      lineHeight: 20,
      weight: FontWeight.w400,
    ),
    labelSmall: style(
      family: DuoFonts.body,
      size: 12,
      lineHeight: 16,
      weight: FontWeight.w500,
    ),
  );
}
