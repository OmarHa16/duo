import 'package:duo/features/location/domain/geo.dart';
import 'package:duo/features/location/domain/place_category.dart';

/// Longest allowed place name, in characters. Matches firestore.rules.
const int placeNameMaxLength = 60;

/// Why a place name is not acceptable.
enum PlaceNameError {
  /// Blank after trimming spaces.
  empty,

  /// Longer than [placeNameMaxLength].
  tooLong,
}

/// Returns why [name] can't be saved, or null when it is valid.
PlaceNameError? validatePlaceName(String name) {
  final trimmed = name.trim();
  if (trimmed.isEmpty) return PlaceNameError.empty;
  if (trimmed.length > placeNameMaxLength) return PlaceNameError.tooLong;
  return null;
}

/// A place the couple has saved on the map (spec §5).
class SavedPlace {
  /// Creates a saved place. The backend assigns [id] when it is stored.
  const SavedPlace({
    required this.id,
    required this.category,
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.createdBy,
  });

  /// Firestore document id.
  final String id;

  /// One of the four categories.
  final PlaceCategory category;

  /// What the couple calls the place.
  final String name;

  /// Degrees north.
  final double latitude;

  /// Degrees east.
  final double longitude;

  /// Auth id of the member who saved it.
  final String createdBy;

  /// The place as a [GeoFix].
  GeoFix get point => GeoFix(latitude: latitude, longitude: longitude);

  /// A copy with the given category or name changed.
  SavedPlace copyWith({PlaceCategory? category, String? name}) {
    return SavedPlace(
      id: id,
      category: category ?? this.category,
      name: name ?? this.name,
      latitude: latitude,
      longitude: longitude,
      createdBy: createdBy,
    );
  }
}
