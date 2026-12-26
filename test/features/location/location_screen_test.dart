import 'package:duo/core/localization/app_locale_controller.dart';
import 'package:duo/core/localization/generated/app_localizations.dart';
import 'package:duo/features/home/application/home_providers.dart';
import 'package:duo/features/location/application/location_providers.dart';
import 'package:duo/features/location/data/in_memory_location_backend.dart';
import 'package:duo/features/location/domain/geo.dart';
import 'package:duo/features/location/domain/place_category.dart';
import 'package:duo/features/location/presentation/location_map.dart';
import 'package:duo/features/location/presentation/location_screen.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/session_override.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

/// Seeds the couple's data and records what the map was asked to draw.
class _Harness {
  _Harness(this.backend);

  final InMemoryLocationBackend backend;
  LocationMapData? lastMap;

  Widget build() {
    return ProviderScope(
      overrides: [
        signedOutSession(),
        coupleIdProvider.overrideWithValue('couple-1'),
        selfUidProvider.overrideWithValue('me'),
        partnerUidProvider.overrideWithValue('partner'),
        locationBackendProvider.overrideWithValue(backend),
        locationMapBuilderProvider.overrideWithValue((context, data) {
          lastMap = data;
          return const SizedBox.expand();
        }),
      ],
      child: const MaterialApp(
        locale: AppLocales.en,
        supportedLocales: AppLocales.supported,
        localizationsDelegates: [
          AppLocalizations.delegate,
          DefaultMaterialLocalizations.delegate,
          DefaultWidgetsLocalizations.delegate,
        ],
        home: LocationScreen(),
      ),
    );
  }
}

/// Lets the in-memory streams deliver their first snapshot.
Future<void> _settle(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 5)),
  );
  await tester.pump();
}

void main() {
  const london = GeoFix(latitude: 51.5, longitude: -0.12);
  const paris = GeoFix(latitude: 48.86, longitude: 2.35);

  testWidgets('shows the saved place in the list and the partner on the map', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    final backend = InMemoryLocationBackend(
      now: () => DateTime.utc(2026, 12, 8),
    );
    await backend.addPlace(
      coupleId: 'couple-1',
      uid: 'me',
      category: PlaceCategory.home,
      name: 'Our flat',
      point: london,
    );
    await backend.publishLocation(
      coupleId: 'couple-1',
      uid: 'partner',
      point: paris,
    );
    final harness = _Harness(backend);

    await tester.pumpWidget(harness.build());
    await _settle(tester);

    expect(find.widgetWithText(ListTile, 'Our flat'), findsOneWidget);
    expect(find.text(_en.locationDistanceUnknown), findsOneWidget);
    final ids = harness.lastMap!.markers.map((m) => m.markerId.value);
    expect(ids, containsAll(['partner', 'place-place-1']));
    expect(harness.lastMap!.lines, isEmpty);
  });

  testWidgets('a paused partner shows as paused and has no pin', (
    tester,
  ) async {
    final backend = InMemoryLocationBackend(
      now: () => DateTime.utc(2026, 12, 8),
    );
    await backend.publishLocation(
      coupleId: 'couple-1',
      uid: 'partner',
      point: paris,
    );
    await backend.pauseSharing(coupleId: 'couple-1', uid: 'partner');
    final harness = _Harness(backend);

    await tester.pumpWidget(harness.build());
    await _settle(tester);

    expect(find.text(_en.locationPartnerPaused), findsOneWidget);
    final ids = harness.lastMap!.markers.map((m) => m.markerId.value);
    expect(ids, isNot(contains('partner')));
  });

  testWidgets('with both pins showing, a route line joins them', (
    tester,
  ) async {
    final backend = InMemoryLocationBackend(
      now: () => DateTime.utc(2026, 12, 8),
    );
    await backend.publishLocation(
      coupleId: 'couple-1',
      uid: 'me',
      point: london,
    );
    await backend.publishLocation(
      coupleId: 'couple-1',
      uid: 'partner',
      point: paris,
    );
    final harness = _Harness(backend);

    await tester.pumpWidget(harness.build());
    await _settle(tester);

    expect(harness.lastMap!.lines, hasLength(1));
    expect(find.textContaining('km away'), findsOneWidget);
  });
}
