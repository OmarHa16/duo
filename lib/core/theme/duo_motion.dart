import 'package:flutter/widgets.dart';

/// Motion helpers. Respects the OS "reduce motion" setting (spec §3).
abstract final class DuoMotion {
  /// Page transition duration (shared-axis slide + fade).
  static const Duration page = Duration(milliseconds: 350);

  /// Card press feedback duration.
  static const Duration press = Duration(milliseconds: 150);

  /// Press scale for cards and buttons.
  static const double pressScale = 0.97;

  /// Returns [duration], or [Duration.zero] when reduced motion is on.
  static Duration of(BuildContext context, Duration duration) {
    return reduced(context) ? Duration.zero : duration;
  }

  /// Whether non-essential animation should be skipped.
  static bool reduced(BuildContext context) {
    return MediaQuery.disableAnimationsOf(context);
  }
}
