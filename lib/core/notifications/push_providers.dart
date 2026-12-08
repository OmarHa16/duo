import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:duo/core/notifications/push_routing.dart';
import 'package:duo/core/notifications/push_service.dart';
import 'package:duo/core/router/app_router.dart';
import 'package:duo/features/home/application/home_providers.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Token storage for push. Needs Firebase initialized, so it is read only
/// after startup.
final pushServiceProvider = Provider<PushService>(
  (ref) => PushService(
    messaging: FirebaseMessaging.instance,
    firestore: FirebaseFirestore.instance,
  ),
);

/// Starts push handling once, at launch. Stores the token whenever someone
/// signs in, and opens the matching screen when a push is tapped.
final pushSyncProvider = Provider<void>((ref) {
  final service = ref.watch(pushServiceProvider);
  final messaging = FirebaseMessaging.instance;
  final router = ref.watch(appRouterProvider);

  StreamSubscription<String>? tokenSub;
  ref.listen<String?>(selfUidProvider, (_, uid) {
    final previous = tokenSub;
    tokenSub = null;
    unawaited(previous?.cancel());
    if (uid == null) return;
    unawaited(
      service.register(uid).then<void>((sub) {
        tokenSub = sub;
      }, onError: (Object error) => debugPrint('Push setup failed: $error')),
    );
  }, fireImmediately: true);

  void open(RemoteMessage message) {
    final route = routeForPushData(message.data);
    if (route == null || ref.read(coupleIdProvider) == null) return;
    unawaited(router.push(route));
  }

  final tapSub = FirebaseMessaging.onMessageOpenedApp.listen(open);
  unawaited(
    messaging.getInitialMessage().then((message) {
      if (message != null) open(message);
    }),
  );

  ref.onDispose(() {
    unawaited(tapSub.cancel());
    unawaited(tokenSub?.cancel());
  });
});
