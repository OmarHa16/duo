import 'package:duo/core/localization/app_locale_controller.dart';
import 'package:duo/core/localization/generated/app_localizations.dart';
import 'package:duo/features/home/application/home_providers.dart';
import 'package:duo/features/location/application/location_providers.dart';
import 'package:duo/features/location/data/in_memory_location_backend.dart';
import 'package:duo/features/location/domain/geo.dart';
import 'package:duo/features/location/presentation/location_map.dart';
import 'package:duo/features/location/presentation/location_screen.dart';
import 'package:duo/features/location/presentation/place_sheet.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/session_override.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

const GeoFix _paris = GeoFix(latitude: 48.86, longitude: 2.35);
const GeoFix _lyon = GeoFix(latitude: 45.76, longitude: 4.84);

ProviderScope _scope({
  required InMemoryLocationBackend backend,
  required Widget home,
  LocationMapBuilder? mapBuilder,
}) {
  return ProviderScope(
    overrides: [
      signedOutSession(),
      coupleIdProvider.overrideWithValue('couple-1'),
      selfUidProvider.overrideWithValue('me'),
      partnerUidProvider.overrideWithValue('partner'),
      locationBackendProvider.overrideWithValue(backend),
      if (mapBuilder != null)
        locationMapBuilderProvider.overrideWithValue(mapBuilder),
    ],
    child: MaterialApp(
      locale: AppLocales.en,
      supportedLocales: AppLocales.supported,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        DefaultMaterialLocalizations.delegate,
        DefaultWidgetsLocalizations.delegate,
      ],
      home: home,
    ),
  );
}

/// Lets the in-memory streams deliver their snapshots.
Future<void> _settle(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 5)),
  );
  await tester.pump();
}

void main() {
  testWidgets(
    'the map is not rebuilt when only the partner sharing timestamp changes',
    (tester) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      final backend = InMemoryLocationBackend(
        now: () => DateTime.utc(2026, 12, 8),
      );
      await backend.publishLocation(
        coupleId: 'couple-1',
        uid: 'partner',
        point: _paris,
      );
      var mapBuilds = 0;
      await tester.pumpWidget(
        _scope(
          backend: backend,
          home: const LocationScreen(),
          mapBuilder: (context, data) {
            mapBuilds++;
            return const SizedBox.expand();
          },
        ),
      );
      await _settle(tester);
      final before = mapBuilds;

      // Same pin, new write: the record changes, the coordinates do not.
      await backend.publishLocation(
        coupleId: 'couple-1',
        uid: 'partner',
        point: _paris,
      );
      await _settle(tester);
      expect(mapBuilds, before, reason: 'unchanged pin must not rebuild');

      // Control: a moved pin does rebuild the map.
      await backend.publishLocation(
        coupleId: 'couple-1',
        uid: 'partner',
        point: _lyon,
      );
      await _settle(tester);
      expect(mapBuilds, greaterThan(before));
    },
  );

  testWidgets('typing clears the Add place name error', (tester) async {
    final backend = InMemoryLocationBackend(
      now: () => DateTime.utc(2026, 12, 8),
    );
    await tester.pumpWidget(
      _scope(
        backend: backend,
        home: const Scaffold(body: PlaceSheet()),
      ),
    );
    await _settle(tester);

    await tester.tap(find.text(_en.locationSavePlace));
    await tester.pump();
    expect(find.text(_en.locationNameEmpty), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Cafe');
    await tester.pump();
    expect(find.text(_en.locationNameEmpty), findsNothing);
  });
}
