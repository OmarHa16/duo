import 'package:duo/core/theme/duo_colors.dart';
import 'package:flutter/material.dart';

/// Picks the background tint for the current time of day (spec Â§3):
/// lavender during the day, indigo at night.
Color timeOfDayTint(DateTime now) {
  final isDay = now.hour >= 6 && now.hour < 18;
  return isDay ? DuoColors.accent : DuoColors.primary;
}
