import 'dart:async';
import 'dart:math';

import 'package:duo/features/auth/data/duo_backend.dart';
import 'package:duo/features/auth/domain/user_profile.dart';
import 'package:duo/features/home/domain/home_models.dart';

/// Pairing code alphabet. Drops characters that look alike (0/O, 1/I).
const String _codeAlphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
const int _codeLength = 6;

class _CodeRecord {
  _CodeRecord(this.ownerUid, this.expiresAt);

  final String ownerUid;
  final DateTime expiresAt;
}

/// An in-memory [DuoBackend] used until Firebase is set up. Data lives only
/// for the life of the app process.
class InMemoryDuoBackend implements DuoBackend {
  /// Creates the fake. [clock] lets tests control time.
  InMemoryDuoBackend({DateTime Function()? clock, Random? random})
    : _clock = clock ?? DateTime.now,
      _random = random ?? Random.secure();

  final DateTime Function() _clock;
  final Random _random;
  final Map<String, UserProfile> _profiles = {};
  final Map<String, _CodeRecord> _codes = {};
  final Map<String, Set<String>> _couples = {};
  final Map<String, Meetup> _meetups = {};
  final Map<String, Map<String, MoodEntry>> _moods = {};
  final Map<String, Map<String, AffectionEntry>> _affection = {};
  final StreamController<void> _changes = StreamController<void>.broadcast();
  int _signInCount = 0;

  /// Tells every open stream to re-read its value.
  void _notify() => _changes.add(null);

  /// A stream that emits [read] now and again after every change.
  Stream<T> _watch<T>(T Function() read) {
    return Stream<T>.multi((controller) {
      controller.add(read());
      final subscription = _changes.stream.listen((_) {
        controller.add(read());
      });
      controller.onCancel = subscription.cancel;
    });
  }

  void _requireMember(String coupleId, String uid) {
    if (!(_couples[coupleId]?.contains(uid) ?? false)) {
      throw StateError('$uid is not a member of $coupleId.');
    }
  }

  @override
  Future<String> signInWithGoogle() async {
    _signInCount++;
    final uid = 'local-user-$_signInCount';
    _profiles.putIfAbsent(uid, () => UserProfile(uid: uid));
    return uid;
  }

  @override
  Future<UserProfile?> getProfile(String uid) async => _profiles[uid];

  @override
  Future<void> saveProfile(UserProfile profile) async {
    _profiles[profile.uid] = profile;
    _notify();
  }

  @override
  Future<PairingCode> createPairingCode(String uid) async {
    final profile = _profiles[uid];
    if (profile != null && profile.isPaired) {
      throw const PairingException(PairingErrorKind.alreadyPaired);
    }
    _codes.removeWhere((_, record) => record.ownerUid == uid);
    final code = _newCode();
    final expiresAt = _clock().add(pairingCodeLifetime);
    _codes[code] = _CodeRecord(uid, expiresAt);
    return PairingCode(code: code, expiresAt: expiresAt);
  }

  @override
  Future<PairPreview> lookupPairingCode(String code, String uid) async {
    final normalized = code.trim().toUpperCase();
    final record = _codes[normalized];
    if (record == null) {
      throw const PairingException(PairingErrorKind.notFound);
    }
    if (!_clock().isBefore(record.expiresAt)) {
      _codes.remove(normalized);
      throw const PairingException(PairingErrorKind.expired);
    }
    if (record.ownerUid == uid) {
      throw const PairingException(PairingErrorKind.ownCode);
    }
    final me = _profiles[uid];
    final owner = _profiles[record.ownerUid];
    if ((me?.isPaired ?? false) || (owner?.isPaired ?? false)) {
      throw const PairingException(PairingErrorKind.alreadyPaired);
    }
    return PairPreview(
      code: normalized,
      ownerUid: record.ownerUid,
      ownerName: owner?.displayName ?? '',
    );
  }

  @override
  Future<void> confirmPairing(String code, String uid) async {
    final preview = await lookupPairingCode(code, uid);
    final coupleId = 'couple-${preview.ownerUid}-$uid';
    _couples[coupleId] = {preview.ownerUid, uid};
    for (final member in [preview.ownerUid, uid]) {
      final profile = _profiles[member];
      if (profile != null) {
        _profiles[member] = profile.copyWith(coupleId: coupleId);
      }
    }
    _codes.remove(preview.code);
    _notify();
  }

  @override
  Future<void> unpair(String uid) async {
    final coupleId = _profiles[uid]?.coupleId;
    if (coupleId == null) return;
    final members = _couples.remove(coupleId) ?? {uid};
    for (final member in members) {
      final profile = _profiles[member];
      if (profile != null) {
        _profiles[member] = profile.copyWith(clearCoupleId: true);
      }
    }
    _notify();
  }

  @override
  Future<void> deleteAccount(String uid) async {
    final coupleId = _profiles[uid]?.coupleId;
    if (coupleId != null) {
      final members = _couples.remove(coupleId) ?? <String>{uid};
      for (final member in members) {
        if (member != uid) {
          final partner = _profiles[member];
          if (partner != null) {
            _profiles[member] = partner.copyWith(clearCoupleId: true);
          }
        }
      }
      _meetups.remove(coupleId);
      _moods.remove(coupleId);
    }
    _profiles.remove(uid);
    _notify();
  }

  @override
  Stream<CoupleDoc> watchCouple(String coupleId) {
    return _watch(
      () => CoupleDoc(
        members: (_couples[coupleId] ?? const <String>{}).toList(),
        meetup: _meetups[coupleId] ?? Meetup.empty,
      ),
    );
  }

  @override
  Stream<UserProfile?> watchProfile(String uid) {
    return _watch<UserProfile?>(() => _profiles[uid]);
  }

  @override
  Future<void> proposeMeetup({
    required String coupleId,
    required String uid,
    required DateTime dateTime,
    required String locationLabel,
  }) async {
    _requireMember(coupleId, uid);
    _meetups[coupleId] = Meetup(
      status: MeetupStatus.proposed,
      proposedBy: uid,
      proposedAt: _clock(),
      dateTime: dateTime,
      locationLabel: locationLabel.trim(),
    );
    _notify();
  }

  @override
  Future<void> agreeMeetup({
    required String coupleId,
    required String uid,
  }) async {
    _requireMember(coupleId, uid);
    final current = _meetups[coupleId] ?? Meetup.empty;
    if (current.status != MeetupStatus.proposed || current.proposedBy == uid) {
      throw StateError('No meetup from your partner to agree to.');
    }
    _meetups[coupleId] = Meetup(
      status: MeetupStatus.agreed,
      proposedBy: current.proposedBy,
      proposedAt: current.proposedAt,
      dateTime: current.dateTime,
      locationLabel: current.locationLabel,
      agreedAt: _clock(),
    );
    _notify();
  }

  @override
  Stream<Map<String, MoodEntry>> watchMoods(String coupleId) {
    return _watch(
      () => Map.unmodifiable(_moods[coupleId] ?? const <String, MoodEntry>{}),
    );
  }

  @override
  Future<void> setMood({
    required String coupleId,
    required String uid,
    required Mood mood,
  }) async {
    _requireMember(coupleId, uid);
    final moods = _moods.putIfAbsent(coupleId, () => {});
    moods[uid] = MoodEntry(mood: mood, updatedAt: _clock());
    _notify();
  }

  @override
  Stream<Map<String, AffectionEntry>> watchAffection(String coupleId) {
    return _watch(
      () => Map.unmodifiable(
        _affection[coupleId] ?? const <String, AffectionEntry>{},
      ),
    );
  }

  @override
  Future<void> setAffection({
    required String coupleId,
    required String uid,
    required int level,
  }) async {
    _requireMember(coupleId, uid);
    RangeError.checkValueInInterval(
      level,
      affectionMinLevel,
      affectionMaxLevel,
      'level',
    );
    final levels = _affection.putIfAbsent(coupleId, () => {});
    levels[uid] = AffectionEntry(level: level, updatedAt: _clock());
    _notify();
  }

  @override
  Future<void> setAffectionCardHidden({
    required String uid,
    required bool hidden,
  }) async {
    final profile = _profiles[uid];
    if (profile == null) return;
    _profiles[uid] = profile.copyWith(hideAffectionCard: hidden);
    _notify();
  }

  String _newCode() {
    while (true) {
      final code = List.generate(
        _codeLength,
        (_) => _codeAlphabet[_random.nextInt(_codeAlphabet.length)],
      ).join();
      if (!_codes.containsKey(code)) return code;
    }
  }
}
