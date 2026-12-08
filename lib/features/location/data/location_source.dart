import 'package:duo/features/location/domain/geo.dart';
import 'package:geolocator/geolocator.dart';

/// Outcome of asking for location access.
enum LocationAccess {
  /// Foreground access is allowed.
  granted,

  /// The user said no for now. Asking again may show the prompt again.
  denied,

  /// The user blocked it. Only system settings can turn it on.
  deniedForever,

  /// Location services are switched off on the device.
  serviceDisabled,
}

/// Reads this device's position. Foreground only in this version (spec §5).
abstract class LocationSource {
  /// True when access is already granted. Never shows a prompt.
  Future<bool> hasAccess();

  /// Checks services and permission, prompting when needed.
  Future<LocationAccess> requestAccess();

  /// One current fix, or null when none can be read.
  Future<GeoFix?> currentFix();

  /// Fixes as the device moves. Only emits when the device has moved enough.
  Stream<GeoFix> fixes();

  /// Opens the system settings page for this app.
  Future<void> openAppSettings();
}

/// [LocationSource] backed by the geolocator plugin.
class GeolocatorLocationSource implements LocationSource {
  /// Creates the source. Fixes are emitted after about 25 metres of movement.
  const GeolocatorLocationSource();

  static const LocationSettings _settings = LocationSettings(
    accuracy: LocationAccuracy.high,
    distanceFilter: 25,
  );

  @override
  Future<bool> hasAccess() async {
    final permission = await Geolocator.checkPermission();
    return _isGranted(permission);
  }

  @override
  Future<LocationAccess> requestAccess() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      return LocationAccess.serviceDisabled;
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (_isGranted(permission)) return LocationAccess.granted;
    if (permission == LocationPermission.deniedForever) {
      return LocationAccess.deniedForever;
    }
    return LocationAccess.denied;
  }

  @override
  Future<GeoFix?> currentFix() async {
    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: _settings,
      );
      return GeoFix(latitude: position.latitude, longitude: position.longitude);
    } on LocationServiceDisabledException {
      return null;
    } on PermissionDeniedException {
      return null;
    }
  }

  @override
  Stream<GeoFix> fixes() {
    return Geolocator.getPositionStream(locationSettings: _settings).map(
      (position) =>
          GeoFix(latitude: position.latitude, longitude: position.longitude),
    );
  }

  @override
  Future<void> openAppSettings() async {
    await Geolocator.openAppSettings();
  }

  bool _isGranted(LocationPermission permission) {
    return permission == LocationPermission.always ||
        permission == LocationPermission.whileInUse;
  }
}
