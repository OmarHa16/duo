import 'package:flutter/material.dart';

/// Duo's color palette from spec Â§3 (light and dark modes).
abstract final class DuoColors {
  // Light mode
  /// Deep midnight indigo, primary brand color.
  static const Color primary = Color(0xFF1B1F3B);

  /// Warm coral-rose, secondary and CTA start color.
  static const Color secondary = Color(0xFFFF6B8A);

  /// Soft lavender, accent and hero gradient end color.
  static const Color accent = Color(0xFFA78BFA);

  /// Success state.
  static const Color success = Color(0xFF34D399);

  /// Warning state.
  static const Color warning = Color(0xFFFBBF24);

  /// Error state.
  static const Color error = Color(0xFFEF4444);

  /// Card and sheet surface (light).
  static const Color surface = Color(0xFFFFFFFF);

  /// Warm cream page background (light).
  static const Color background = Color(0xFFFAF7F2);

  /// Muted text (light).
  static const Color muted = Color(0xFF6B7280);

  // Dark mode
  /// Dark page background.
  static const Color darkBackground = Color(0xFF0F1220);

  /// Dark card and sheet surface.
  static const Color darkSurface = Color(0xFF1A1E33);

  /// Dark primary (lavender).
  static const Color darkPrimary = Color(0xFFA78BFA);

  /// Dark secondary (lighter coral).
  static const Color darkSecondary = Color(0xFFFF8FA8);

  /// Text on dark surfaces.
  static const Color darkOnSurface = Color(0xFFF5F5FA);

  /// Muted text on dark surfaces.
  static const Color darkMuted = Color(0xFF9CA3AF);
}
