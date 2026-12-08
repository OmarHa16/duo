import 'package:duo/features/location/domain/geo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

/// What the map should draw. Kept apart from the widget so tests can check
/// it without a platform map view.
class LocationMapData {
  /// Creates the data for one frame of the map.
  const LocationMapData({
    required this.markers,
    required this.lines,
    required this.focus,
  });

  /// Saved places and pins.
  final Set<Marker> markers;

  /// The straight route line between the two pins, when both exist.
  final Set<Polyline> lines;

  /// Where the camera opens. Null when nothing is known yet.
  final LatLng? focus;
}

/// Builds the map widget from [LocationMapData].
typedef LocationMapBuilder = Widget Function(
  BuildContext context,
  LocationMapData data,
);

/// The map builder. Tests override this so no platform map is needed.
final locationMapBuilderProvider = Provider<LocationMapBuilder>(
  (ref) => buildGoogleMap,
);

/// The real Google map. Needs the Maps API key set in the Android manifest.
Widget buildGoogleMap(BuildContext context, LocationMapData data) {
  final focus = data.focus;
  return GoogleMap(
    initialCameraPosition: CameraPosition(
      target: focus ?? const LatLng(20, 0),
      zoom: focus == null ? 2 : 12,
    ),
    markers: data.markers,
    polylines: data.lines,
    zoomControlsEnabled: false,
    mapToolbarEnabled: false,
  );
}

/// Converts a domain point to the map's coordinate type.
LatLng toLatLng(GeoFix point) => LatLng(point.latitude, point.longitude);
