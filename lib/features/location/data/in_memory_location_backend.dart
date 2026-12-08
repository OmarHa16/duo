import 'dart:async';

import 'package:duo/features/location/data/location_backend.dart';
import 'package:duo/features/location/domain/geo.dart';
import 'package:duo/features/location/domain/live_location.dart';
import 'package:duo/features/location/domain/place_category.dart';
import 'package:duo/features/location/domain/saved_place.dart';

/// Keeps locations in memory. Used in tests and until Firebase is wired in.
class InMemoryLocationBackend implements LocationBackend {
  /// Creates an empty backend. [now] supplies timestamps.
  InMemoryLocationBackend({DateTime Function()? now})
    : _now = now ?? DateTime.now;

  final DateTime Function() _now;
  final Map<String, Map<String, SavedPlace>> _places = {};
  final Map<String, Map<String, LiveLocation>> _locations = {};
  final StreamController<void> _placeChanges = StreamController.broadcast();
  final StreamController<void> _locationChanges = StreamController.broadcast();
  int _nextId = 0;

  /// Stops the change notifiers. Call when the backend is discarded.
  Future<void> close() async {
    await _placeChanges.close();
    await _locationChanges.close();
  }

  @override
  Stream<List<SavedPlace>> watchPlaces(String coupleId) {
    return _watch(_placeChanges.stream, () => _placesOf(coupleId));
  }

  @override
  Stream<List<LiveLocation>> watchLocations(String coupleId) {
    return _watch(_locationChanges.stream, () => _locationsOf(coupleId));
  }

  @override
  Future<void> addPlace({
    required String coupleId,
    required String uid,
    required PlaceCategory category,
    required String name,
    required GeoFix point,
  }) async {
    _checkPoint(point);
    _nextId += 1;
    final id = 'place-$_nextId';
    _places.putIfAbsent(coupleId, () => {})[id] = SavedPlace(
      id: id,
      category: category,
      name: name.trim(),
      latitude: point.latitude,
      longitude: point.longitude,
      createdBy: uid,
    );
    _placeChanges.add(null);
  }

  @override
  Future<void> updatePlace({
    required String coupleId,
    required SavedPlace place,
  }) async {
    final places = _places[coupleId];
    if (places == null || !places.containsKey(place.id)) {
      throw StateError('No place ${place.id} in couple $coupleId');
    }
    places[place.id] = place.copyWith(name: place.name.trim());
    _placeChanges.add(null);
  }

  @override
  Future<void> deletePlace({
    required String coupleId,
    required String placeId,
  }) async {
    _places[coupleId]?.remove(placeId);
    _placeChanges.add(null);
  }

  @override
  Future<void> publishLocation({
    required String coupleId,
    required String uid,
    required GeoFix point,
  }) async {
    _checkPoint(point);
    _locations.putIfAbsent(coupleId, () => {})[uid] = LiveLocation(
      uid: uid,
      sharing: true,
      latitude: point.latitude,
      longitude: point.longitude,
      updatedAt: _now(),
    );
    _locationChanges.add(null);
  }

  @override
  Future<void> pauseSharing({
    required String coupleId,
    required String uid,
  }) async {
    _locations.putIfAbsent(coupleId, () => {})[uid] = LiveLocation(
      uid: uid,
      sharing: false,
      updatedAt: _now(),
    );
    _locationChanges.add(null);
  }

  List<SavedPlace> _placesOf(String coupleId) {
    return List.unmodifiable(_places[coupleId]?.values ?? const <SavedPlace>[]);
  }

  List<LiveLocation> _locationsOf(String coupleId) {
    return List.unmodifiable(
      _locations[coupleId]?.values ?? const <LiveLocation>[],
    );
  }

  Stream<T> _watch<T>(Stream<void> changes, T Function() read) async* {
    yield read();
    yield* changes.map((_) => read());
  }

  void _checkPoint(GeoFix point) {
    if (!point.isValid) {
      throw ArgumentError.value(point, 'point', 'Coordinates are out of range');
    }
  }
}
