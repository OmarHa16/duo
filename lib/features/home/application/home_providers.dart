import 'package:duo/features/auth/application/session_controller.dart';
import 'package:duo/features/auth/domain/user_profile.dart';
import 'package:duo/features/home/domain/home_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The signed-in user's couple id, or null when not paired.
final coupleIdProvider = Provider<String?>(
  (ref) => ref.watch(sessionProvider).profile?.coupleId,
);

/// The signed-in user's auth id, or null when signed out.
final selfUidProvider = Provider<String?>(
  (ref) => ref.watch(sessionProvider).uid,
);

/// The couple document (members and meetup), live from the backend.
final coupleProvider = StreamProvider<CoupleDoc?>((ref) {
  final coupleId = ref.watch(coupleIdProvider);
  if (coupleId == null) return Stream.value(null);
  return ref.watch(duoBackendProvider).watchCouple(coupleId);
});

/// The signed-in user's profile and settings, live.
final selfProfileProvider = StreamProvider<UserProfile?>((ref) {
  final uid = ref.watch(selfUidProvider);
  if (uid == null) return Stream.value(null);
  return ref.watch(duoBackendProvider).watchProfile(uid);
});

/// The partner's auth id, or null when there is no couple yet.
final partnerUidProvider = Provider<String?>((ref) {
  final uid = ref.watch(selfUidProvider);
  final couple = ref.watch(coupleProvider).value;
  if (uid == null || couple == null) return null;
  return couple.partnerOf(uid);
});

/// The partner's profile and settings, live.
final partnerProfileProvider = StreamProvider<UserProfile?>((ref) {
  final partnerUid = ref.watch(partnerUidProvider);
  if (partnerUid == null) return Stream.value(null);
  return ref.watch(duoBackendProvider).watchProfile(partnerUid);
});

/// Every member's mood, keyed by auth id, live.
final moodsProvider = StreamProvider<Map<String, MoodEntry>>((ref) {
  final coupleId = ref.watch(coupleIdProvider);
  if (coupleId == null) return Stream.value(const {});
  return ref.watch(duoBackendProvider).watchMoods(coupleId);
});

/// Every member's affection level, keyed by auth id, live.
final affectionProvider = StreamProvider<Map<String, AffectionEntry>>((ref) {
  final coupleId = ref.watch(coupleIdProvider);
  if (coupleId == null) return Stream.value(const {});
  return ref.watch(duoBackendProvider).watchAffection(coupleId);
});
