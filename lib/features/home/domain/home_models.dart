/// The twelve moods a user can pick (spec §2.3). The enum name is the key
/// stored in Firestore, so renaming a value is a data migration.
enum Mood {
  /// Over the moon.
  ecstatic,

  /// Good and content.
  happy,

  /// Relaxed and at peace.
  calm,

  /// Neither good nor bad.
  neutral,

  /// Low energy.
  tired,

  /// Under pressure.
  stressed,

  /// Down.
  sad,

  /// Worried or uneasy.
  anxious,

  /// Frustrated or upset.
  angry,

  /// Missing company.
  lonely,

  /// Unwell.
  sick,

  /// Full of energy.
  excited;

  /// Returns the mood stored under [key], or null for an unknown key.
  static Mood? fromKey(String? key) {
    for (final mood in values) {
      if (mood.name == key) return mood;
    }
    return null;
  }
}

/// Lowest affection level (spec §2.3: a 5-level slider).
const int affectionMinLevel = 1;

/// Highest affection level.
const int affectionMaxLevel = 5;

/// One member's mood and when they last set it.
class MoodEntry {
  /// Creates a mood entry. [updatedAt] is null while a write is pending.
  const MoodEntry({required this.mood, this.updatedAt});

  /// The mood picked.
  final Mood mood;

  /// When the mood was last set.
  final DateTime? updatedAt;
}

/// One member's affection-wanted level and when they last set it.
class AffectionEntry {
  /// Creates an affection entry for [level] (1 to 5).
  const AffectionEntry({required this.level, this.updatedAt});

  /// The level, from [affectionMinLevel] to [affectionMaxLevel].
  final int level;

  /// When the level was last set.
  final DateTime? updatedAt;
}

/// Where a meetup stands. Matches `couples/{id}.meetup.status` in Firestore.
enum MeetupStatus {
  /// No meetup set.
  none,

  /// One member suggested a time; the other has not agreed yet.
  proposed,

  /// Both members agreed to the time.
  agreed,
}

/// The couple's meetup (spec §6 `couples.meetup`).
class Meetup {
  /// Creates a meetup. Defaults to "none".
  const Meetup({
    this.status = MeetupStatus.none,
    this.proposedBy,
    this.proposedAt,
    this.dateTime,
    this.locationLabel = '',
    this.agreedAt,
  });

  /// A couple with no meetup yet.
  static const Meetup empty = Meetup();

  /// Current state.
  final MeetupStatus status;

  /// Auth id of the member who last suggested a time.
  final String? proposedBy;

  /// When the suggestion was made.
  final DateTime? proposedAt;

  /// The suggested or agreed date and time.
  final DateTime? dateTime;

  /// Free-text place, for example "our favourite café".
  final String locationLabel;

  /// When the partner agreed. Null unless [status] is agreed.
  final DateTime? agreedAt;
}

/// The couple document as the home page needs it.
class CoupleDoc {
  /// Creates the couple snapshot.
  const CoupleDoc({required this.members, this.meetup = Meetup.empty});

  /// Auth ids of both members.
  final List<String> members;

  /// The current meetup.
  final Meetup meetup;

  /// The other member's auth id, given [uid] is one member. Null if none.
  String? partnerOf(String uid) {
    for (final member in members) {
      if (member != uid) return member;
    }
    return null;
  }
}
