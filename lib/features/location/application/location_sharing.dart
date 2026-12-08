import 'dart:async';

import 'package:duo/features/home/application/home_providers.dart';
import 'package:duo/features/location/application/location_providers.dart';
import 'package:duo/features/location/data/location_source.dart';
import 'package:duo/features/location/domain/geo.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// What the sharing switch and its message show.
enum SharingStatus {
  /// Not sharing.
  off,

  /// Sharing live from this device.
  on,

  /// Permission was refused, so sharing could not start.
  denied,

  /// Permission is blocked; only system settings can allow it.
  deniedForever,

  /// Location services are switched off on the device.
  serviceDisabled,
}

/// Publishes this device's location while sharing is on (spec §5).
///
/// Foreground only: fixes flow while the app is open. Background sharing is
/// deferred. On launch, sharing resumes only when access was already granted,
/// so the app never shows a permission prompt by itself.
class LocationSharing extends Notifier<SharingStatus> {
  StreamSubscription<GeoFix>? _subscription;

  @override
  SharingStatus build() {
    ref
      ..onDispose(() => unawaited(_subscription?.cancel()))
      ..listen(selfLocationProvider, (_, self) {
        if (self?.sharing == true && _subscription == null) {
          unawaited(resumeWithoutPrompt());
        }
      }, fireImmediately: true);
    return SharingStatus.off;
  }

  /// Asks for access if needed, then starts publishing fixes.
  Future<void> enable() async {
    final coupleId = ref.read(coupleIdProvider);
    final uid = ref.read(selfUidProvider);
    if (coupleId == null || uid == null) return;
    final source = ref.read(locationSourceProvider);
    final access = await source.requestAccess();
    if (access != LocationAccess.granted) {
      state = _statusFor(access);
      return;
    }
    _start(coupleId, uid);
    state = SharingStatus.on;
    final first = await source.currentFix();
    if (first != null && _subscription != null) {
      await _publish(coupleId, uid, first);
    }
  }

  /// Stops publishing and removes this device's coordinates from the couple.
  Future<void> disable() async {
    final coupleId = ref.read(coupleIdProvider);
    final uid = ref.read(selfUidProvider);
    await _stop();
    state = SharingStatus.off;
    if (coupleId != null && uid != null) {
      await ref
          .read(locationBackendProvider)
          .pauseSharing(coupleId: coupleId, uid: uid);
    }
  }

  /// Restarts publishing after launch when sharing was on. Only resumes when
  /// access already exists; otherwise pauses for the partner. Never prompts.
  Future<void> resumeWithoutPrompt() async {
    final coupleId = ref.read(coupleIdProvider);
    final uid = ref.read(selfUidProvider);
    if (coupleId == null || uid == null) return;
    if (await ref.read(locationSourceProvider).hasAccess()) {
      _start(coupleId, uid);
      state = SharingStatus.on;
      return;
    }
    // No access any more: tell the partner sharing is paused.
    await ref
        .read(locationBackendProvider)
        .pauseSharing(coupleId: coupleId, uid: uid);
    state = SharingStatus.denied;
  }

  void _start(String coupleId, String uid) {
    unawaited(_subscription?.cancel());
    _subscription = ref.read(locationSourceProvider).fixes().listen((fix) {
      unawaited(_publish(coupleId, uid, fix));
    });
  }

  Future<void> _stop() async {
    final subscription = _subscription;
    _subscription = null;
    await subscription?.cancel();
  }

  Future<void> _publish(String coupleId, String uid, GeoFix fix) {
    return ref
        .read(locationBackendProvider)
        .publishLocation(coupleId: coupleId, uid: uid, point: fix);
  }

  SharingStatus _statusFor(LocationAccess access) {
    return switch (access) {
      LocationAccess.granted => SharingStatus.on,
      LocationAccess.denied => SharingStatus.denied,
      LocationAccess.deniedForever => SharingStatus.deniedForever,
      LocationAccess.serviceDisabled => SharingStatus.serviceDisabled,
    };
  }
}

/// This device's sharing status and controls.
final locationSharingProvider =
    NotifierProvider<LocationSharing, SharingStatus>(LocationSharing.new);
