import 'package:duo/features/location/domain/geo.dart';
import 'package:duo/features/location/domain/live_location.dart';
import 'package:duo/features/location/domain/place_category.dart';
import 'package:duo/features/location/domain/saved_place.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('distanceMeters', () {
    test('London to Paris is about 344 km', () {
      const london = GeoFix(latitude: 51.5074, longitude: -0.1278);
      const paris = GeoFix(latitude: 48.8566, longitude: 2.3522);

      final meters = distanceMeters(london, paris);

      expect(meters, closeTo(343500, 1500));
    });

    test('the distance from a point to itself is zero', () {
      const point = GeoFix(latitude: 10, longitude: 20);

      expect(distanceMeters(point, point), 0);
    });
  });

  group('GeoFix.isValid', () {
    test('accepts the edges of the degree ranges', () {
      expect(const GeoFix(latitude: -90, longitude: 180).isValid, isTrue);
    });

    test('rejects latitudes and longitudes out of range', () {
      expect(const GeoFix(latitude: 91, longitude: 0).isValid, isFalse);
      expect(const GeoFix(latitude: 0, longitude: 181).isValid, isFalse);
    });
  });

  group('validatePlaceName', () {
    test('refuses a blank name, even with spaces', () {
      expect(validatePlaceName(''), PlaceNameError.empty);
      expect(validatePlaceName('   '), PlaceNameError.empty);
    });

    test('accepts a name of exactly the maximum length', () {
      final name = 'a' * placeNameMaxLength;

      expect(validatePlaceName(name), isNull);
    });

    test('refuses a name one character over the maximum', () {
      final name = 'a' * (placeNameMaxLength + 1);

      expect(validatePlaceName(name), PlaceNameError.tooLong);
    });
  });

  group('PlaceCategory.fromKey', () {
    test('maps every stored key back to its category', () {
      for (final category in PlaceCategory.values) {
        expect(PlaceCategory.fromKey(category.key), category);
      }
    });

    test('returns null for an unknown key', () {
      expect(PlaceCategory.fromKey('bogus'), isNull);
    });
  });

  group('LiveLocation.pin', () {
    test('is null while sharing is paused, even if coordinates remain', () {
      const location = LiveLocation(
        uid: 'partner',
        sharing: false,
        latitude: 1,
        longitude: 2,
      );

      expect(location.pin, isNull);
    });

    test('is null when sharing is on but no fix has arrived', () {
      const location = LiveLocation(uid: 'partner', sharing: true);

      expect(location.pin, isNull);
    });

    test('is the point while sharing is on', () {
      const location = LiveLocation(
        uid: 'partner',
        sharing: true,
        latitude: 1,
        longitude: 2,
      );

      expect(location.pin?.latitude, 1);
      expect(location.pin?.longitude, 2);
    });
  });
}
