import 'package:duo/core/localization/generated/app_localizations.dart';
import 'package:duo/features/location/application/location_providers.dart';
import 'package:duo/features/location/domain/geo.dart';
import 'package:duo/features/location/domain/live_location.dart';
import 'package:duo/features/location/domain/saved_place.dart';
import 'package:duo/features/location/presentation/location_labels.dart';
import 'package:duo/features/location/presentation/location_map.dart';
import 'package:duo/features/location/presentation/location_panel.dart';
import 'package:duo/features/location/presentation/place_sheet.dart';
import 'package:duo/features/settings/presentation/profile_avatar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

/// The Location tracker (spec §5): saved places, live partner pin, a straight
/// route line and the distance between us. Always free.
class LocationScreen extends ConsumerWidget {
  /// Creates the Location screen.
  const LocationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final places = ref.watch(savedPlacesProvider).value ?? const [];
    // Watch only the pin coordinates: a change to the sharing flag or the
    // timestamp alone must not rebuild the map. Records compare by value, so
    // an unchanged position does not trigger a rebuild.
    final selfPin = _pinFrom(ref.watch(selfLocationProvider.select(_coordsOf)));
    final partnerPin = _pinFrom(
      ref.watch(partnerLocationProvider.select(_coordsOf)),
    );
    final data = _mapData(
      l10n: l10n,
      routeColor: Theme.of(context).colorScheme.primary,
      places: places,
      selfPin: selfPin,
      partnerPin: partnerPin,
    );
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.locationTitle),
        actions: const [ProfileAvatarAction()],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showPlaceSheet(context),
        icon: const Icon(Icons.add_location_alt_outlined),
        label: Text(l10n.locationAddPlace),
      ),
      body: Column(
        children: [
          Expanded(
            flex: 5,
            child: ref.watch(locationMapBuilderProvider)(context, data),
          ),
          const Expanded(flex: 4, child: LocationPanel()),
        ],
      ),
    );
  }
}

/// A pin's coordinates as a record, which compares by value.
typedef _Coords = ({double latitude, double longitude});

_Coords? _coordsOf(LiveLocation? location) {
  final pin = location?.pin;
  if (pin == null) return null;
  return (latitude: pin.latitude, longitude: pin.longitude);
}

GeoFix? _pinFrom(_Coords? coords) {
  if (coords == null) return null;
  return GeoFix(latitude: coords.latitude, longitude: coords.longitude);
}

LocationMapData _mapData({
  required AppLocalizations l10n,
  required Color routeColor,
  required List<SavedPlace> places,
  required GeoFix? selfPin,
  required GeoFix? partnerPin,
}) {
  final markers = <Marker>{
    for (final place in places)
      Marker(
        markerId: MarkerId('place-${place.id}'),
        position: toLatLng(place.point),
        icon: BitmapDescriptor.defaultMarkerWithHue(
          placeCategoryHue(place.category),
        ),
        infoWindow: InfoWindow(title: place.name),
      ),
    if (selfPin != null)
      Marker(
        markerId: const MarkerId('self'),
        position: toLatLng(selfPin),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
        infoWindow: InfoWindow(title: l10n.locationYou),
      ),
    if (partnerPin != null)
      Marker(
        markerId: const MarkerId('partner'),
        position: toLatLng(partnerPin),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange),
        infoWindow: InfoWindow(title: l10n.locationPartnerLabel),
      ),
  };
  final lines = <Polyline>{
    if (selfPin != null && partnerPin != null)
      Polyline(
        polylineId: const PolylineId('route'),
        points: [toLatLng(selfPin), toLatLng(partnerPin)],
        color: routeColor,
        width: 4,
      ),
  };
  final anchor =
      selfPin ?? partnerPin ?? (places.isEmpty ? null : places.first.point);
  return LocationMapData(
    markers: markers,
    lines: lines,
    focus: anchor == null ? null : toLatLng(anchor),
  );
}
