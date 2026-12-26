import 'dart:async';

import 'package:duo/core/localization/generated/app_localizations.dart';
import 'package:duo/core/widgets/duo_card.dart';
import 'package:duo/features/location/application/location_providers.dart';
import 'package:duo/features/location/application/location_sharing.dart';
import 'package:duo/features/location/domain/geo.dart';
import 'package:duo/features/location/domain/live_location.dart';
import 'package:duo/features/location/presentation/location_labels.dart';
import 'package:duo/features/location/presentation/place_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The scrolling area under the map: sharing switch, partner status and the
/// saved places list.
class LocationPanel extends ConsumerWidget {
  /// Creates the panel.
  const LocationPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final status = ref.watch(locationSharingProvider);
    final self = ref.watch(selfLocationProvider);
    final partner = ref.watch(partnerLocationProvider);
    final placesAsync = ref.watch(savedPlacesProvider);
    final places = placesAsync.value ?? const [];
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
      children: [
        _SharingCard(status: status),
        const SizedBox(height: 12),
        _PartnerCard(partner: partner, selfPin: self?.pin),
        const SizedBox(height: 20),
        Text(
          l10n.locationPlacesTitle,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        if (!placesAsync.hasValue && placesAsync.isLoading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (places.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(l10n.locationNoPlaces),
          )
        else
          ...places.map(
            (place) => ListTile(
              leading: Icon(placeCategoryIcon(place.category)),
              title: Text(place.name),
              subtitle: Text(placeCategoryLabel(l10n, place.category)),
              onTap: () => showPlaceSheet(context, existing: place),
            ),
          ),
      ],
    );
  }
}

class _SharingCard extends ConsumerWidget {
  const _SharingCard({required this.status});

  final SharingStatus status;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final notifier = ref.read(locationSharingProvider.notifier);
    return DuoCard(
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          children: [
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.locationSharingTitle),
              subtitle: Text(_message(l10n)),
              value: status == SharingStatus.on,
              onChanged: (value) {
                unawaited(value ? notifier.enable() : notifier.disable());
              },
            ),
            if (status == SharingStatus.denied)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => unawaited(notifier.enable()),
                  child: Text(l10n.locationTryAgain),
                ),
              ),
            if (status == SharingStatus.deniedForever)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => unawaited(
                    ref.read(locationSourceProvider).openAppSettings(),
                  ),
                  child: Text(l10n.locationOpenSettings),
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _message(AppLocalizations l10n) {
    return switch (status) {
      SharingStatus.on => l10n.locationSharingOn,
      SharingStatus.off => l10n.locationSharingOff,
      SharingStatus.denied => l10n.locationPermissionDenied,
      SharingStatus.deniedForever => l10n.locationPermissionForever,
      SharingStatus.serviceDisabled => l10n.locationServiceOff,
    };
  }
}

class _PartnerCard extends StatelessWidget {
  const _PartnerCard({required this.partner, required this.selfPin});

  final LiveLocation? partner;
  final GeoFix? selfPin;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final current = partner;
    final partnerPin = current?.pin;
    final mine = selfPin;
    final String message;
    if (current != null && !current.sharing) {
      message = l10n.locationPartnerPaused;
    } else if (partnerPin == null) {
      message = l10n.locationPartnerWaiting;
    } else if (mine == null) {
      message = l10n.locationDistanceUnknown;
    } else {
      message = formatDistance(l10n, distanceMeters(mine, partnerPin));
    }
    return DuoCard(
      child: Material(
        type: MaterialType.transparency,
        child: ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.favorite_outline),
          title: Text(l10n.locationPartnerLabel),
          subtitle: Text(message),
        ),
      ),
    );
  }
}
