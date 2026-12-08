import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:duo/features/location/data/location_backend.dart';
import 'package:duo/features/location/domain/geo.dart';
import 'package:duo/features/location/domain/live_location.dart';
import 'package:duo/features/location/domain/place_category.dart';
import 'package:duo/features/location/domain/saved_place.dart';

/// Firestore-backed locations. Rules in firestore.rules enforce who may write.
class FirebaseLocationBackend implements LocationBackend {
  /// Creates the backend around a Firestore instance.
  FirebaseLocationBackend({required FirebaseFirestore firestore})
    : _db = firestore;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> _places(String coupleId) {
    return _db.collection('couples').doc(coupleId).collection('places');
  }

  CollectionReference<Map<String, dynamic>> _locations(String coupleId) {
    return _db.collection('couples').doc(coupleId).collection('locations');
  }

  @override
  Stream<List<SavedPlace>> watchPlaces(String coupleId) {
    return _places(coupleId)
        .snapshots()
        .map((snapshot) => snapshot.docs.map(_placeFrom).nonNulls.toList());
  }

  @override
  Stream<List<LiveLocation>> watchLocations(String coupleId) {
    return _locations(coupleId).snapshots().map(
      (snapshot) => [for (final doc in snapshot.docs) _locationFrom(doc)],
    );
  }

  @override
  Future<void> addPlace({
    required String coupleId,
    required String uid,
    required PlaceCategory category,
    required String name,
    required GeoFix point,
  }) async {
    await _places(coupleId).add({
      'category': category.key,
      'name': name.trim(),
      'latitude': point.latitude,
      'longitude': point.longitude,
      'createdBy': uid,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> updatePlace({
    required String coupleId,
    required SavedPlace place,
  }) async {
    await _places(coupleId).doc(place.id).update({
      'category': place.category.key,
      'name': place.name.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> deletePlace({
    required String coupleId,
    required String placeId,
  }) async {
    await _places(coupleId).doc(placeId).delete();
  }

  @override
  Future<void> publishLocation({
    required String coupleId,
    required String uid,
    required GeoFix point,
  }) async {
    await _locations(coupleId).doc(uid).set({
      'sharing': true,
      'latitude': point.latitude,
      'longitude': point.longitude,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  @override
  Future<void> pauseSharing({
    required String coupleId,
    required String uid,
  }) async {
    // Deleting the coordinates keeps a paused partner's last point off the
    // server entirely.
    await _locations(coupleId).doc(uid).set({
      'sharing': false,
      'latitude': FieldValue.delete(),
      'longitude': FieldValue.delete(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  SavedPlace? _placeFrom(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    final category = PlaceCategory.fromKey(data['category']);
    final name = data['name'];
    final latitude = data['latitude'];
    final longitude = data['longitude'];
    final createdBy = data['createdBy'];
    if (category == null ||
        name is! String ||
        latitude is! num ||
        longitude is! num ||
        createdBy is! String) {
      return null;
    }
    return SavedPlace(
      id: doc.id,
      category: category,
      name: name,
      latitude: latitude.toDouble(),
      longitude: longitude.toDouble(),
      createdBy: createdBy,
    );
  }

  LiveLocation _locationFrom(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const <String, dynamic>{};
    final latitude = data['latitude'];
    final longitude = data['longitude'];
    final updatedAt = data['updatedAt'];
    return LiveLocation(
      uid: doc.id,
      sharing: data['sharing'] == true,
      latitude: latitude is num ? latitude.toDouble() : null,
      longitude: longitude is num ? longitude.toDouble() : null,
      updatedAt: updatedAt is Timestamp ? updatedAt.toDate() : null,
    );
  }
}
