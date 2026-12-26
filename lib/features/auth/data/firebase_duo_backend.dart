import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:duo/features/auth/data/duo_backend.dart';
import 'package:duo/features/auth/domain/user_profile.dart';
import 'package:duo/features/home/domain/home_models.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// Pairing code alphabet. Drops characters that look alike (0/O, 1/I).
const String _codeAlphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
const int _codeLength = 6;

/// Firebase implementation of [DuoBackend].
///
/// Profiles and pairing codes live in Firestore. Confirming a pairing and
/// unpairing run in Cloud Functions (`functions/src/index.ts`), because the
/// security rules never let a client write a couple or another user's profile.
class FirebaseDuoBackend implements DuoBackend {
  /// Creates the backend. [region] must match the deployed functions.
  /// [serverClientId] is the web OAuth client ID from `google-services.json`,
  /// needed for Google sign-in on Android.
  FirebaseDuoBackend({
    required this.region,
    required this.serverClientId,
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
    DateTime Function()? clock,
    Random? random,
  }) : _auth = auth ?? FirebaseAuth.instance,
       _firestore = firestore ?? FirebaseFirestore.instance,
       _clock = clock ?? DateTime.now,
       _random = random ?? Random.secure();

  /// Cloud Functions region, for example `us-central1`.
  final String region;

  /// Web OAuth client ID. Empty until Google sign-in is enabled.
  final String serverClientId;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final DateTime Function() _clock;
  final Random _random;

  Future<void>? _googleReady;

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');

  CollectionReference<Map<String, dynamic>> get _codes =>
      _firestore.collection('pairing_codes');

  CollectionReference<Map<String, dynamic>> get _couples =>
      _firestore.collection('couples');

  FirebaseFunctions get _callable =>
      FirebaseFunctions.instanceFor(region: region);

  @override
  Future<String> signInWithGoogle() async {
    await (_googleReady ??= GoogleSignIn.instance.initialize(
      serverClientId: serverClientId.isEmpty ? null : serverClientId,
    ));
    final account = await GoogleSignIn.instance.authenticate();
    final idToken = account.authentication.idToken;
    if (idToken == null) {
      throw StateError('Google sign-in returned no ID token.');
    }
    final result = await _auth.signInWithCredential(
      GoogleAuthProvider.credential(idToken: idToken),
    );
    final user = result.user;
    if (user == null) throw StateError('Firebase sign-in returned no user.');
    return user.uid;
  }

  @override
  Future<UserProfile?> getProfile(String uid) async {
    final data = (await _users.doc(uid).get()).data();
    if (data == null) return null;
    return _profileFrom(uid, data);
  }

  @override
  Future<void> saveProfile(UserProfile profile) async {
    // coupleId is deliberately absent: the rules and Cloud Functions own it.
    await _users.doc(profile.uid).set({
      'uid': profile.uid,
      'displayName': profile.displayName,
      'birthDate': profile.birthDate == null
          ? null
          : Timestamp.fromDate(profile.birthDate!),
      'photoBase64': profile.photoBase64,
      'languageKey': profile.languageKey,
      'termsAccepted': profile.termsAccepted,
      'privacyAccepted': profile.privacyAccepted,
      'onboarded': profile.onboarded,
    }, SetOptions(merge: true));
  }

  @override
  Future<PairingCode> createPairingCode(String uid) async {
    final me = (await _users.doc(uid).get()).data();
    if (me?['coupleId'] != null) {
      throw const PairingException(PairingErrorKind.alreadyPaired);
    }

    final batch = _firestore.batch();
    final earlier = await _codes.where('ownerUid', isEqualTo: uid).get();
    for (final doc in earlier.docs) {
      batch.delete(doc.reference);
    }

    final code = await _newCode();
    final expiresAt = _clock().add(pairingCodeLifetime);
    batch.set(_codes.doc(code), {
      'ownerUid': uid,
      'expiresAt': Timestamp.fromDate(expiresAt),
      'createdAt': FieldValue.serverTimestamp(),
    });
    await batch.commit();
    return PairingCode(code: code, expiresAt: expiresAt);
  }

  @override
  Future<PairPreview> lookupPairingCode(String code, String uid) async {
    final data = await _call('lookupPairingCode', {'code': code});
    return PairPreview(
      code: data['code'] as String? ?? code,
      ownerUid: data['ownerUid'] as String? ?? '',
      ownerName: data['ownerName'] as String? ?? '',
    );
  }

  @override
  Future<void> confirmPairing(String code, String uid) async {
    await _call('confirmPairing', {'code': code});
  }

  @override
  Future<void> unpair(String uid) async {
    await _call('unpair');
  }

  @override
  Future<void> deleteAccount(String uid) async {
    await _call('deleteAccount');
    // The server removed the sign-in; clear the local Google and Firebase
    // sessions too so the next sign-in starts fresh.
    await GoogleSignIn.instance.signOut();
    await _auth.signOut();
  }

  @override
  Stream<CoupleDoc> watchCouple(String coupleId) {
    return _couples.doc(coupleId).snapshots().map((snap) {
      final data = snap.data() ?? const <String, dynamic>{};
      final members = data['members'] as List<dynamic>? ?? const [];
      return CoupleDoc(
        members: members.cast<String>(),
        meetup: _meetupFrom(data['meetup']),
      );
    });
  }

  @override
  Stream<UserProfile?> watchProfile(String uid) {
    return _users.doc(uid).snapshots().map((snap) {
      final data = snap.data();
      return data == null ? null : _profileFrom(uid, data);
    });
  }

  @override
  Future<void> proposeMeetup({
    required String coupleId,
    required String uid,
    required DateTime dateTime,
    required String locationLabel,
  }) async {
    // Rules check that proposedBy is the caller.
    await _couples.doc(coupleId).update({
      'meetup': {
        'status': 'proposed',
        'proposedBy': uid,
        'proposedAt': FieldValue.serverTimestamp(),
        'dateTime': Timestamp.fromDate(dateTime),
        'locationLabel': locationLabel.trim(),
      },
    });
  }

  @override
  Future<void> agreeMeetup({required String coupleId, required String uid}) {
    final ref = _couples.doc(coupleId);
    return _firestore.runTransaction((transaction) async {
      final snap = await transaction.get(ref);
      final current = _meetupFrom(snap.data()?['meetup']);
      if (current.status != MeetupStatus.proposed ||
          current.proposedBy == uid) {
        throw StateError('No meetup from your partner to agree to.');
      }
      transaction.update(ref, {
        'meetup.status': 'agreed',
        'meetup.agreedBy': uid,
        'meetup.agreedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  @override
  Stream<Map<String, MoodEntry>> watchMoods(String coupleId) {
    return _couples.doc(coupleId).collection('moods').snapshots().map((snap) {
      final moods = <String, MoodEntry>{};
      for (final doc in snap.docs) {
        final data = doc.data();
        final mood = Mood.fromKey(data['mood'] as String?);
        if (mood == null) continue;
        moods[doc.id] = MoodEntry(
          mood: mood,
          updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
        );
      }
      return moods;
    });
  }

  @override
  Future<void> setMood({
    required String coupleId,
    required String uid,
    required Mood mood,
  }) async {
    await _couples.doc(coupleId).collection('moods').doc(uid).set({
      'mood': mood.name,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Stream<Map<String, AffectionEntry>> watchAffection(String coupleId) {
    return _couples.doc(coupleId).collection('affection').snapshots().map((
      snap,
    ) {
      final levels = <String, AffectionEntry>{};
      for (final doc in snap.docs) {
        final data = doc.data();
        final level = data['level'] as int?;
        if (level == null) continue;
        levels[doc.id] = AffectionEntry(
          level: level,
          updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
        );
      }
      return levels;
    });
  }

  @override
  Future<void> setAffection({
    required String coupleId,
    required String uid,
    required int level,
  }) async {
    RangeError.checkValueInInterval(
      level,
      affectionMinLevel,
      affectionMaxLevel,
      'level',
    );
    await _couples.doc(coupleId).collection('affection').doc(uid).set({
      'level': level,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> setAffectionCardHidden({
    required String uid,
    required bool hidden,
  }) async {
    await _users.doc(uid).set({
      'settings': {'hideAffectionCard': hidden},
    }, SetOptions(merge: true));
  }

  Meetup _meetupFrom(Object? raw) {
    if (raw is! Map<String, dynamic>) return Meetup.empty;
    final status = switch (raw['status']) {
      'proposed' => MeetupStatus.proposed,
      'agreed' => MeetupStatus.agreed,
      _ => MeetupStatus.none,
    };
    return Meetup(
      status: status,
      proposedBy: raw['proposedBy'] as String?,
      proposedAt: (raw['proposedAt'] as Timestamp?)?.toDate(),
      dateTime: (raw['dateTime'] as Timestamp?)?.toDate(),
      locationLabel: raw['locationLabel'] as String? ?? '',
      agreedAt: (raw['agreedAt'] as Timestamp?)?.toDate(),
    );
  }

  Future<String> _newCode() async {
    while (true) {
      final code = List.generate(
        _codeLength,
        (_) => _codeAlphabet[_random.nextInt(_codeAlphabet.length)],
      ).join();
      final taken = (await _codes.doc(code).get()).exists;
      if (!taken) return code;
    }
  }

  /// Calls a Cloud Function and maps its pairing errors to [PairingException].
  Future<Map<String, dynamic>> _call(
    String name, [
    Map<String, dynamic> data = const {},
  ]) async {
    try {
      final result = await _callable.httpsCallable(name).call<dynamic>(data);
      final raw = result.data;
      return raw is Map ? Map<String, dynamic>.from(raw) : <String, dynamic>{};
    } on FirebaseFunctionsException catch (error) {
      final kind = _pairingKind(error.message);
      if (kind == null) rethrow;
      throw PairingException(kind);
    }
  }

  PairingErrorKind? _pairingKind(String? key) => switch (key) {
    'notFound' => PairingErrorKind.notFound,
    'expired' => PairingErrorKind.expired,
    'ownCode' => PairingErrorKind.ownCode,
    'alreadyPaired' => PairingErrorKind.alreadyPaired,
    _ => null,
  };

  UserProfile _profileFrom(String uid, Map<String, dynamic> data) {
    return UserProfile(
      uid: uid,
      displayName: data['displayName'] as String? ?? '',
      birthDate: (data['birthDate'] as Timestamp?)?.toDate(),
      photoBase64: data['photoBase64'] as String?,
      languageKey: data['languageKey'] as String?,
      termsAccepted: data['termsAccepted'] as bool? ?? false,
      privacyAccepted: data['privacyAccepted'] as bool? ?? false,
      onboarded: data['onboarded'] as bool? ?? false,
      coupleId: data['coupleId'] as String?,
      hideAffectionCard:
          (data['settings'] as Map<String, dynamic>?)?['hideAffectionCard']
              as bool? ??
          false,
    );
  }
}
