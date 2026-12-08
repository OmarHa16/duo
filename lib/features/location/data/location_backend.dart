import 'package:duo/features/location/domain/geo.dart';
import 'package:duo/features/location/domain/live_location.dart';
import 'package:duo/features/location/domain/place_category.dart';
import 'package:duo/features/location/domain/saved_place.dart';

/// Saved places and live locations for a couple.
///
/// Firestore rules limit writes to the member who owns them, so clients write
/// their own location only and place edits are checked against createdBy.
abstract class LocationBackend {
  /// The couple's saved places, live.
  Stream<List<SavedPlace>> watchPlaces(String coupleId);

  /// Both members' sharing state, live.
  Stream<List<LiveLocation>> watchLocations(String coupleId);

  /// Saves a new place created by [uid].
  Future<void> addPlace({
    required String coupleId,
    required String uid,
    required PlaceCategory category,
    required String name,
    required GeoFix point,
  });

  /// Saves a changed category or name for an existing [place].
  Future<void> updatePlace({
    required String coupleId,
    required SavedPlace place,
  });

  /// Removes a place for both members.
  Future<void> deletePlace({required String coupleId, required String placeId});

  /// Shares [point] as [uid]'s current location.
  Future<void> publishLocation({
    required String coupleId,
    required String uid,
    required GeoFix point,
  });

  /// Turns sharing off for [uid] and removes its coordinates.
  Future<void> pauseSharing({required String coupleId, required String uid});
}
