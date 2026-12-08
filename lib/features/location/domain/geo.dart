import 'dart:math' as math;

/// Mean Earth radius in metres, used by the haversine formula.
const double earthRadiusMeters = 6371000;

/// One position in degrees.
class GeoFix {
  /// Creates a fix. Use [isValid] to check the range before saving it.
  const GeoFix({required this.latitude, required this.longitude});

  /// Degrees north, from -90 to 90.
  final double latitude;

  /// Degrees east, from -180 to 180.
  final double longitude;

  /// True when both values are inside the valid degree ranges.
  bool get isValid =>
      latitude >= -90 &&
      latitude <= 90 &&
      longitude >= -180 &&
      longitude <= 180;
}

/// Great-circle distance between two fixes, in metres.
double distanceMeters(GeoFix a, GeoFix b) {
  final dLat = _radians(b.latitude - a.latitude);
  final dLng = _radians(b.longitude - a.longitude);
  final sinLat = math.sin(dLat / 2);
  final sinLng = math.sin(dLng / 2);
  final h =
      sinLat * sinLat +
      math.cos(_radians(a.latitude)) *
          math.cos(_radians(b.latitude)) *
          sinLng *
          sinLng;
  return 2 * earthRadiusMeters * math.asin(math.min(1, math.sqrt(h)));
}

double _radians(double degrees) => degrees * math.pi / 180;
