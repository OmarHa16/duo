import 'package:duo/features/auth/domain/user_profile.dart';
import 'package:duo/features/home/domain/home_models.dart';

/// A pairing code a user can share with their partner.
class PairingCode {
  /// Creates a code that is valid until [expiresAt].
  const PairingCode({required this.code, required this.expiresAt});

  /// The code the partner types in.
  final String code;

  /// When the code stops working.
  final DateTime expiresAt;
}

/// What the entering user sees before confirming a pairing.
class PairPreview {
  /// Creates a preview of the partner who owns [code].
  const PairPreview({
    required this.code,
    required this.ownerUid,
    required this.ownerName,
  });

  /// The code that was entered.
  final String code;

  /// The partner's auth id.
  final String ownerUid;

  /// The partner's display name, shown on the confirmation step.
  final String ownerName;
}

/// Reasons a pairing attempt fails. The UI maps each to a localized message.
enum PairingErrorKind {
  /// No live code matches what was typed.
  notFound,

  /// The code existed but its 10-minute window has passed.
  expired,

  /// The user typed their own code.
  ownCode,

  /// One of the two users is already paired.
  alreadyPaired,
}

/// Thrown when a pairing step cannot complete.
class PairingException implements Exception {
  /// Creates an exception of [kind].
  const PairingException(this.kind);

  /// Why the step failed.
  final PairingErrorKind kind;

  @override
  String toString() => 'PairingException($kind)';
}

/// Everything the app needs from the backend. The fake implementation backs
/// Section 1 until Firebase is set up; a Firebase implementation replaces it.
abstract interface class DuoBackend {
  /// Signs the user in and returns their auth id.
  Future<String> signInWithGoogle();

  /// Loads a user's profile, or null if none exists yet.
  Future<UserProfile?> getProfile(String uid);

  /// Creates or replaces a user's profile.
  Future<void> saveProfile(UserProfile profile);

  /// Creates a 10-minute pairing code for [uid]. Replaces any earlier code.
  Future<PairingCode> createPairingCode(String uid);

  /// Looks up [code] for [uid]. Writes nothing.
  Future<PairPreview> lookupPairingCode(String code, String uid);

  /// Creates the couple for [uid] and the partner who owns [code].
  Future<void> confirmPairing(String code, String uid);

  /// Removes the couple link for both members.
  Future<void> unpair(String uid);

  /// Deletes [uid]'s account, its couple and its data, and its sign-in.
  Future<void> deleteAccount(String uid);

  /// Streams the couple's members and meetup.
  Stream<CoupleDoc> watchCouple(String coupleId);

  /// Streams one user's profile, including their settings. Null if missing.
  Stream<UserProfile?> watchProfile(String uid);

  /// Suggests a meetup. Replaces any earlier suggestion or agreed meetup.
  Future<void> proposeMeetup({
    required String coupleId,
    required String uid,
    required DateTime dateTime,
    required String locationLabel,
  });

  /// Agrees to the partner's suggested meetup. Fails if there is none.
  Future<void> agreeMeetup({required String coupleId, required String uid});

  /// Streams every member's mood, keyed by auth id.
  Stream<Map<String, MoodEntry>> watchMoods(String coupleId);

  /// Sets the caller's mood.
  Future<void> setMood({
    required String coupleId,
    required String uid,
    required Mood mood,
  });

  /// Streams every member's affection level, keyed by auth id.
  Stream<Map<String, AffectionEntry>> watchAffection(String coupleId);

  /// Sets the caller's affection level, from [affectionMinLevel] to
  /// [affectionMaxLevel].
  Future<void> setAffection({
    required String coupleId,
    required String uid,
    required int level,
  });

  /// Shows or hides the affection card for [uid]. Hidden for both partners
  /// when either one hides it.
  Future<void> setAffectionCardHidden({
    required String uid,
    required bool hidden,
  });
}

/// How long a pairing code stays valid (spec Section 1: within 10 minutes).
const Duration pairingCodeLifetime = Duration(minutes: 10);
