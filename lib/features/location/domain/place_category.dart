/// The four saved-place categories (spec §5).
enum PlaceCategory {
  /// Places we like going back to.
  favorite('favorite'),

  /// Places that mean something to us as a couple.
  love('love'),

  /// Where one of us lives or stays.
  home('home'),

  /// Places on our list to visit.
  wantToGo('want_to_go');

  PlaceCategory(this.key);

  /// The value stored in Firestore. Changing it breaks saved data.
  final String key;

  /// Maps a stored key back to its category, or null when unknown.
  static PlaceCategory? fromKey(Object? key) {
    for (final category in values) {
      if (category.key == key) return category;
    }
    return null;
  }
}
