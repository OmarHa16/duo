/// A user's profile as stored by the backend.
class UserProfile {
  /// Creates a profile for [uid].
  const UserProfile({
    required this.uid,
    this.displayName = '',
    this.birthDate,
    this.photoBase64,
    this.languageKey,
    this.termsAccepted = false,
    this.privacyAccepted = false,
    this.onboarded = false,
    this.coupleId,
    this.hideAffectionCard = false,
  });

  /// Auth user id.
  final String uid;

  /// Name the user chose during onboarding.
  final String displayName;

  /// Date of birth. Onboarding requires the user to be at least 18.
  final DateTime? birthDate;

  /// The profile photo as base64 JPEG, small enough to store in the profile
  /// document and sync to the partner. Null when there is no photo.
  final String? photoBase64;

  /// Language key from `AppLocales.keyOf`, for example `en` or `zh_Hans`.
  final String? languageKey;

  /// Required consent to the terms of service.
  final bool termsAccepted;

  /// Required consent to the privacy policy.
  final bool privacyAccepted;

  /// True once onboarding has been completed.
  final bool onboarded;

  /// Id of the couple this user belongs to. Null until paired.
  final String? coupleId;

  /// True when this user has hidden the affection card. The card is hidden
  /// for both partners when either one sets this (spec §2.3).
  final bool hideAffectionCard;

  /// Whether the user has a couple (is paired).
  bool get isPaired => coupleId != null;

  /// Returns a copy with the given fields replaced.
  ///
  /// Pass [clearCoupleId] to remove the couple link (used on unpair), and
  /// [clearPhoto] to remove the photo.
  UserProfile copyWith({
    String? displayName,
    DateTime? birthDate,
    String? photoBase64,
    bool clearPhoto = false,
    String? languageKey,
    bool? termsAccepted,
    bool? privacyAccepted,
    bool? onboarded,
    String? coupleId,
    bool clearCoupleId = false,
    bool? hideAffectionCard,
  }) {
    return UserProfile(
      uid: uid,
      displayName: displayName ?? this.displayName,
      birthDate: birthDate ?? this.birthDate,
      photoBase64: clearPhoto ? null : (photoBase64 ?? this.photoBase64),
      languageKey: languageKey ?? this.languageKey,
      termsAccepted: termsAccepted ?? this.termsAccepted,
      privacyAccepted: privacyAccepted ?? this.privacyAccepted,
      onboarded: onboarded ?? this.onboarded,
      coupleId: clearCoupleId ? null : (coupleId ?? this.coupleId),
      hideAffectionCard: hideAffectionCard ?? this.hideAffectionCard,
    );
  }
}

/// Minimum age to use Duo (spec Section 1: DOB 18+).
const int minimumAge = 18;

/// Whether someone born on [birthDate] is at least [age] years old on [today].
bool isAtLeastAge(DateTime birthDate, DateTime today, {int age = minimumAge}) {
  var years = today.year - birthDate.year;
  final beforeBirthday =
      today.month < birthDate.month ||
      (today.month == birthDate.month && today.day < birthDate.day);
  if (beforeBirthday) years--;
  return years >= age;
}

/// Display name rules: 1 to 30 characters after trimming.
bool isValidDisplayName(String raw) {
  final trimmed = raw.trim();
  return trimmed.isNotEmpty && trimmed.length <= 30;
}
