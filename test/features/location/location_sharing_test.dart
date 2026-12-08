import 'dart:async';

import 'package:duo/features/home/application/home_providers.dart';
import 'package:duo/features/location/application/location_providers.dart';
import 'package:duo/features/location/application/location_sharing.dart';
import 'package:duo/features/location/data/in_memory_location_backend.dart';
import 'package:duo/features/location/data/location_source.dart';
import 'package:duo/features/location/domain/geo.dart';
import 'package:duo/features/location/domain/live_location.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// A location source the test drives by hand.
class FakeLocationSource implements LocationSource {
  FakeLocationSource({this.access = LocationAccess.granted, this.fix});

  final LocationAccess access;
  final GeoFix? fix;
  final StreamController<GeoFix> fixController =
      StreamController<GeoFix>.broadcast();

  @override
  Future<bool> hasAccess() async => access == LocationAccess.granted;

  @override
  Future<LocationAccess> requestAccess() async => access;

  @override
  Future<GeoFix?> currentFix() async => fix;

  @override
  Stream<GeoFix> fixes() => fixController.stream;

  @override
  Future<void> openAppSettings() async {}
}

/// Serves one fixed location and records which members were paused.
class RecordingBackend extends InMemoryLocationBackend {
  RecordingBackend(this._seeded, this.pauses);

  final LiveLocation _seeded;
  final List<String> pauses;

  @override
  Stream<List<LiveLocation>> watchLocations(String coupleId) =>
      Stream.value([_seeded]);

  @override
  Future<void> pauseSharing({
    required String coupleId,
    required String uid,
  }) async {
    pauses.add(uid);
  }
}

/// Lets queued futures and stream events run.
Future<void> settle() async {
  await Future<void>.delayed(const Duration(milliseconds: 20));
}

void main() {
  const london = GeoFix(latitude: 51.5, longitude: -0.12);
  late InMemoryLocationBackend backend;
  late FakeLocationSource source;
  late ProviderContainer container;

  ProviderContainer makeContainer() {
    return ProviderContainer(
      overrides: [
        coupleIdProvider.overrideWithValue('couple-1'),
        selfUidProvider.overrideWithValue('me'),
        locationBackendProvider.overrideWithValue(backend),
        locationSourceProvider.overrideWithValue(source),
      ],
    );
  }

  setUp(() {
    backend = InMemoryLocationBackend(now: () => DateTime.utc(2026, 12, 8));
  });

  tearDown(() async {
    container.dispose();
    await source.fixController.close();
    await backend.close();
  });

  test('turning sharing on publishes the current fix', () async {
    source = FakeLocationSource(fix: london);
    container = makeContainer();

    await container.read(locationSharingProvider.notifier).enable();
    await settle();

    expect(container.read(locationSharingProvider), SharingStatus.on);
    final self = (await backend.watchLocations('couple-1').first).single;
    expect(self.uid, 'me');
    expect(self.pin?.latitude, 51.5);
  });

  test('later movement keeps publishing while sharing is on', () async {
    source = FakeLocationSource();
    container = makeContainer();
    await container.read(locationSharingProvider.notifier).enable();

    source.fixController.add(const GeoFix(latitude: 40, longitude: 1));
    await settle();

    final self = (await backend.watchLocations('couple-1').first).single;
    expect(self.pin?.latitude, 40);
  });

  test(
    'a refused permission leaves sharing off and publishes nothing',
    () async {
      source = FakeLocationSource(access: LocationAccess.denied, fix: london);
      container = makeContainer();

      await container.read(locationSharingProvider.notifier).enable();
      await settle();

      expect(container.read(locationSharingProvider), SharingStatus.denied);
      expect(await backend.watchLocations('couple-1').first, isEmpty);
    },
  );

  test('turning sharing off pauses it for the partner', () async {
    source = FakeLocationSource(fix: london);
    container = makeContainer();
    final notifier = container.read(locationSharingProvider.notifier);
    await notifier.enable();
    await settle();

    await notifier.disable();

    expect(container.read(locationSharingProvider), SharingStatus.off);
    final self = (await backend.watchLocations('couple-1').first).single;
    expect(self.sharing, isFalse);
    expect(self.pin, isNull);
  });

  test('on resume without access, sharing pauses and never prompts', () async {
    source = FakeLocationSource(access: LocationAccess.denied);
    final pauses = <String>[];
    backend = RecordingBackend(
      const LiveLocation(
        uid: 'me',
        sharing: true,
        latitude: 51.5,
        longitude: -0.12,
      ),
      pauses,
    );
    container = makeContainer();

    await container
        .read(locationSharingProvider.notifier)
        .resumeWithoutPrompt();

    expect(pauses, ['me']);
    expect(container.read(locationSharingProvider), SharingStatus.denied);
  });

  test('on resume with access, sharing restarts and is on', () async {
    source = FakeLocationSource(fix: london);
    container = makeContainer();

    await container
        .read(locationSharingProvider.notifier)
        .resumeWithoutPrompt();

    expect(container.read(locationSharingProvider), SharingStatus.on);
  });
}
