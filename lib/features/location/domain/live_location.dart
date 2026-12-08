import 'package:duo/features/location/domain/geo.dart';

/// One member's sharing state and last shared point.
///
/// When sharing is off, no coordinates are stored at all, so a paused partner
/// reveals nothing about where they were.
class LiveLocation {
  /// Creates a snapshot of one member's location state.
  const LiveLocation({
    required this.uid,
    required this.sharing,
    this.latitude,
    this.longitude,
    this.updatedAt,
  });

  /// Auth id of the member this describes.
  final String uid;

  /// True while the member is sharing live.
  final bool sharing;

  /// Last shared latitude, present only while sharing.
  final double? latitude;

  /// Last shared longitude, present only while sharing.
  final double? longitude;

  /// When the point was last written, if known.
  final DateTime? updatedAt;

  /// The point to draw on the map. Null when paused or no fix has arrived.
  GeoFix? get pin {
    final lat = latitude;
    final lng = longitude;
    if (!sharing || lat == null || lng == null) return null;
    return GeoFix(latitude: lat, longitude: lng);
  }
}
