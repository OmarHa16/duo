import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:duo/core/localization/generated/app_localizations.dart';
import 'package:duo/features/home/application/home_providers.dart';
import 'package:duo/features/location/application/location_providers.dart';
import 'package:duo/features/location/data/location_source.dart';
import 'package:duo/features/location/domain/geo.dart';
import 'package:duo/features/location/domain/place_category.dart';
import 'package:duo/features/location/domain/saved_place.dart';
import 'package:duo/features/location/presentation/location_labels.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Opens the add or edit sheet for a saved place.
Future<void> showPlaceSheet(BuildContext context, {SavedPlace? existing}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => PlaceSheet(existing: existing),
  );
}

/// Add or edit one place. Adding uses the device's current location.
class PlaceSheet extends ConsumerStatefulWidget {
  /// Creates the sheet. Pass [existing] to edit or delete that place.
  const PlaceSheet({this.existing, super.key});

  /// The place being edited, or null when adding.
  final SavedPlace? existing;

  @override
  ConsumerState<PlaceSheet> createState() => _PlaceSheetState();
}

class _PlaceSheetState extends ConsumerState<PlaceSheet> {
  late final TextEditingController _name = TextEditingController(
    text: widget.existing?.name ?? '',
  );
  late PlaceCategory _category =
      widget.existing?.category ?? PlaceCategory.favorite;
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save(AppLocalizations l10n) async {
    final nameError = validatePlaceName(_name.text);
    if (nameError != null) {
      setState(() {
        _error = nameError == PlaceNameError.empty
            ? l10n.locationNameEmpty
            : l10n.locationNameTooLong(placeNameMaxLength.toString());
      });
      return;
    }
    final coupleId = ref.read(coupleIdProvider);
    final uid = ref.read(selfUidProvider);
    if (coupleId == null || uid == null) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final backend = ref.read(locationBackendProvider);
    final existing = widget.existing;
    try {
      if (existing == null) {
        final point = await _currentPoint(l10n);
        if (point == null || !mounted) return;
        await backend.addPlace(
          coupleId: coupleId,
          uid: uid,
          category: _category,
          name: _name.text,
          point: point,
        );
      } else {
        await backend.updatePlace(
          coupleId: coupleId,
          place: existing.copyWith(category: _category, name: _name.text),
        );
      }
      if (mounted) Navigator.of(context).pop();
    } on FirebaseException {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = l10n.locationSaveFailed;
      });
    }
  }

  /// The device's position for a new place, or null with [_error] set.
  Future<GeoFix?> _currentPoint(AppLocalizations l10n) async {
    final source = ref.read(locationSourceProvider);
    final access = await source.requestAccess();
    if (!mounted) return null;
    if (access != LocationAccess.granted) {
      setState(() {
        _busy = false;
        _error = l10n.locationPermissionDenied;
      });
      return null;
    }
    final fix = await source.currentFix();
    if (!mounted) return null;
    if (fix == null) {
      setState(() {
        _busy = false;
        _error = l10n.locationNoCurrentFix;
      });
    }
    return fix;
  }

  Future<void> _delete(AppLocalizations l10n) async {
    final place = widget.existing;
    if (place == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.locationDeleteTitle),
        content: Text(l10n.locationDeleteBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.locationCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.locationDeletePlace),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final coupleId = ref.read(coupleIdProvider);
    if (coupleId == null) return;
    await ref
        .read(locationBackendProvider)
        .deletePlace(coupleId: coupleId, placeId: place.id);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final editing = widget.existing != null;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            editing ? l10n.locationEditPlace : l10n.locationAddPlace,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _name,
            maxLength: placeNameMaxLength,
            // Typing clears the error, so it never sits on a field that is
            // already fixed. The next save re-checks the name.
            onChanged: (_) {
              if (_error != null) setState(() => _error = null);
            },
            decoration: InputDecoration(
              labelText: l10n.locationPlaceName,
              errorText: _error,
            ),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<PlaceCategory>(
            initialValue: _category,
            decoration: InputDecoration(labelText: l10n.locationPlaceCategory),
            items: [
              for (final category in PlaceCategory.values)
                DropdownMenuItem(
                  value: category,
                  child: Row(
                    children: [
                      Icon(placeCategoryIcon(category), size: 18),
                      const SizedBox(width: 8),
                      Text(placeCategoryLabel(l10n, category)),
                    ],
                  ),
                ),
            ],
            onChanged: (value) {
              if (value != null) setState(() => _category = value);
            },
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              if (editing)
                TextButton.icon(
                  onPressed: _busy ? null : () => _delete(l10n),
                  icon: const Icon(Icons.delete_outline),
                  label: Text(l10n.locationDeletePlace),
                ),
              const Spacer(),
              FilledButton(
                onPressed: _busy ? null : () => _save(l10n),
                child: Text(l10n.locationSavePlace),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
