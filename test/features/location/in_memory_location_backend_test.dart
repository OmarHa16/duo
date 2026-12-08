import 'package:duo/features/location/data/in_memory_location_backend.dart';
import 'package:duo/features/location/domain/geo.dart';
import 'package:duo/features/location/domain/place_category.dart';
import 'package:duo/features/location/domain/saved_place.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const coupleId = 'couple-1';
  const london = GeoFix(latitude: 51.5, longitude: -0.12);
  late InMemoryLocationBackend backend;

  setUp(() {
    backend = InMemoryLocationBackend(now: () => DateTime.utc(2026, 12, 8));
  });

  tearDown(() => backend.close());

  test(
    'a saved place appears in the watch stream, with its name trimmed',
    () async {
      await backend.addPlace(
        coupleId: coupleId,
        uid: 'me',
        category: PlaceCategory.home,
        name: '  Our flat  ',
        point: london,
      );

      final places = await backend.watchPlaces(coupleId).first;

      expect(places.single.name, 'Our flat');
      expect(places.single.category, PlaceCategory.home);
      expect(places.single.createdBy, 'me');
    },
  );

  test('deleting a place removes it for the couple', () async {
    await backend.addPlace(
      coupleId: coupleId,
      uid: 'me',
      category: PlaceCategory.love,
      name: 'Pier',
      point: london,
    );
    final id = (await backend.watchPlaces(coupleId).first).single.id;

    await backend.deletePlace(coupleId: coupleId, placeId: id);

    expect(await backend.watchPlaces(coupleId).first, isEmpty);
  });

  test('editing a place changes its category and name', () async {
    await backend.addPlace(
      coupleId: coupleId,
      uid: 'me',
      category: PlaceCategory.love,
      name: 'Pier',
      point: london,
    );
    final place = (await backend.watchPlaces(coupleId).first).single;

    await backend.updatePlace(
      coupleId: coupleId,
      place: place.copyWith(category: PlaceCategory.wantToGo, name: 'Bridge'),
    );

    final updated = (await backend.watchPlaces(coupleId).first).single;
    expect(updated.category, PlaceCategory.wantToGo);
    expect(updated.name, 'Bridge');
    expect(updated.createdBy, 'me');
  });

  test('editing a place that does not exist is refused', () {
    const ghost = SavedPlace(
      id: 'missing',
      category: PlaceCategory.favorite,
      name: 'Nowhere',
      latitude: 1,
      longitude: 1,
      createdBy: 'me',
    );

    expect(
      () => backend.updatePlace(coupleId: coupleId, place: ghost),
      throwsStateError,
    );
  });

  test('publishing a location makes its pin visible to the couple', () async {
    await backend.publishLocation(
      coupleId: coupleId,
      uid: 'partner',
      point: london,
    );

    final locations = await backend.watchLocations(coupleId).first;

    expect(locations.single.uid, 'partner');
    expect(locations.single.pin?.latitude, 51.5);
  });

  test('pausing sharing removes the coordinates entirely', () async {
    await backend.publishLocation(
      coupleId: coupleId,
      uid: 'partner',
      point: london,
    );

    await backend.pauseSharing(coupleId: coupleId, uid: 'partner');

    final location = (await backend.watchLocations(coupleId).first).single;
    expect(location.sharing, isFalse);
    expect(location.latitude, isNull);
    expect(location.longitude, isNull);
    expect(location.pin, isNull);
  });

  test('an out-of-range point is refused before it is stored', () {
    expect(
      () => backend.publishLocation(
        coupleId: coupleId,
        uid: 'me',
        point: const GeoFix(latitude: 120, longitude: 0),
      ),
      throwsArgumentError,
    );
  });
}
