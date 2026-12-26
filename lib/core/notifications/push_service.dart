import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

/// Stores this device's push token for the signed-in user.
///
/// The token sits in `users/{uid}/private/push`, which only its owner can read
/// (see firestore.rules). The server reads it to deliver invites.
class PushService {
  /// Creates the service around the messaging and Firestore instances.
  PushService({required this.messaging, required this.firestore});

  /// Firebase Cloud Messaging, used for permission and tokens.
  final FirebaseMessaging messaging;

  /// Firestore, where the token is stored.
  final FirebaseFirestore firestore;

  DocumentReference<Map<String, dynamic>> _tokenDoc(String uid) {
    return firestore
        .collection('users')
        .doc(uid)
        .collection('private')
        .doc('push');
  }

  /// Asks for notification permission, stores the current token for [uid],
  /// and keeps it current when FCM rotates it. Cancel the returned
  /// subscription on sign-out.
  Future<StreamSubscription<String>> register(String uid) async {
    await messaging.requestPermission();
    final token = await messaging.getToken();
    if (token != null) await _store(uid, token);
    return messaging.onTokenRefresh.listen(
      (fresh) => unawaited(_store(uid, fresh)),
    );
  }

  /// Removes the stored token for [uid], so this device stops receiving
  /// pushes meant for the account that is signing out.
  Future<void> clearToken(String uid) async {
    try {
      await _tokenDoc(uid).delete();
    } on FirebaseException catch (error) {
      debugPrint('Clearing the push token failed: ${error.code}');
    }
  }

  Future<void> _store(String uid, String token) async {
    try {
      await _tokenDoc(uid).set({
        'fcmToken': token,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } on FirebaseException catch (error) {
      // Without a stored token the partner gets no push, but the invite still
      // works from inside the app. Log it so it can be traced.
      debugPrint('Storing the push token failed: ${error.code}');
    }
  }
}
