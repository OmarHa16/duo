import 'package:duo/core/localization/generated/app_localizations.dart';
import 'package:duo/features/location/domain/place_category.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

/// Icon shown for a place category in the list and sheet.
IconData placeCategoryIcon(PlaceCategory category) {
  return switch (category) {
    PlaceCategory.favorite => Icons.star_outline,
    PlaceCategory.love => Icons.favorite_border,
    PlaceCategory.home => Icons.home_outlined,
    PlaceCategory.wantToGo => Icons.flag_outlined,
  };
}

/// Marker colour hue for a place category on the map.
double placeCategoryHue(PlaceCategory category) {
  return switch (category) {
    PlaceCategory.favorite => BitmapDescriptor.hueRose,
    PlaceCategory.love => BitmapDescriptor.hueViolet,
    PlaceCategory.home => BitmapDescriptor.hueGreen,
    PlaceCategory.wantToGo => BitmapDescriptor.hueAzure,
  };
}

/// Localised name of a place category.
String placeCategoryLabel(AppLocalizations l10n, PlaceCategory category) {
  return switch (category) {
    PlaceCategory.favorite => l10n.locationCategoryFavorite,
    PlaceCategory.love => l10n.locationCategoryLove,
    PlaceCategory.home => l10n.locationCategoryHome,
    PlaceCategory.wantToGo => l10n.locationCategoryWantToGo,
  };
}

/// Localised distance: metres under a kilometre, otherwise kilometres.
String formatDistance(AppLocalizations l10n, double meters) {
  if (meters < 1000) {
    return l10n.locationDistanceMeters(meters.round().toString());
  }
  return l10n.locationDistanceKilometers((meters / 1000).toStringAsFixed(1));
}
