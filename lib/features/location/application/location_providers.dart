import 'package:duo/core/config/clock.dart';
import 'package:duo/features/home/application/home_providers.dart';
import 'package:duo/features/location/data/in_memory_location_backend.dart';
import 'package:duo/features/location/data/location_backend.dart';
import 'package:duo/features/location/data/location_source.dart';
import 'package:duo/features/location/domain/live_location.dart';
import 'package:duo/features/location/domain/saved_place.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Location backend. Bootstrap swaps in the Firebase backend.
final locationBackendProvider = Provider<LocationBackend>((ref) {
  final backend = InMemoryLocationBackend(now: ref.watch(clockProvider));
  ref.onDispose(backend.close);
  return backend;
});

/// Device location source. Tests override this with a fake.
final locationSourceProvider = Provider<LocationSource>(
  (ref) => const GeolocatorLocationSource(),
);

/// The couple's saved places, live. Empty when not paired.
final savedPlacesProvider = StreamProvider<List<SavedPlace>>((ref) {
  final coupleId = ref.watch(coupleIdProvider);
  if (coupleId == null) return Stream.value(const []);
  return ref.watch(locationBackendProvider).watchPlaces(coupleId);
});

/// Both members' sharing state, live. Empty when not paired.
final locationsProvider = StreamProvider<List<LiveLocation>>((ref) {
  final coupleId = ref.watch(coupleIdProvider);
  if (coupleId == null) return Stream.value(const []);
  return ref.watch(locationBackendProvider).watchLocations(coupleId);
});

/// This device's user's location state, or null until the first snapshot.
final selfLocationProvider = Provider<LiveLocation?>((ref) {
  final uid = ref.watch(selfUidProvider);
  return _find(ref.watch(locationsProvider).value, uid);
});

/// The partner's location state, or null until the first snapshot.
final partnerLocationProvider = Provider<LiveLocation?>((ref) {
  final uid = ref.watch(partnerUidProvider);
  return _find(ref.watch(locationsProvider).value, uid);
});

LiveLocation? _find(List<LiveLocation>? locations, String? uid) {
  if (locations == null || uid == null) return null;
  for (final location in locations) {
    if (location.uid == uid) return location;
  }
  return null;
}
