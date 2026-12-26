/// Who wrote a chat turn.
enum AiRole {
  /// Written by a partner.
  user,

  /// Written by the mediator.
  ai,
}

/// Why the AI stopped mediating a message (spec §2.10).
enum AiFlag {
  /// The message suggests someone may be at risk: show help resources.
  crisis,

  /// Abuse, threats or unsafe output: the AI does not mediate.
  safety,
}

/// One message in the mediation chat.
class AiTurn {
  /// Creates a chat turn. [authorName] and [isMine] describe who wrote a
  /// partner message; [isAdvice] marks a note the mediator left for this
  /// partner.
  const AiTurn({
    required this.role,
    required this.text,
    this.authorName = '',
    this.isMine = true,
    this.isAdvice = false,
  });

  /// Who wrote it.
  final AiRole role;

  /// What was written.
  final String text;

  /// The partner's name for a message written by the other partner, or empty.
  final String authorName;

  /// True when this partner wrote it.
  final bool isMine;

  /// True for a note the mediator left for this partner.
  final bool isAdvice;
}

/// The couple's shared active session, as this partner can see it.
class AiCurrentSession {
  /// Creates the snapshot.
  const AiCurrentSession({
    this.sessionId,
    this.turns = const [],
    this.advice = const [],
  });

  /// The active session, or null when there is none.
  final String? sessionId;

  /// Both partners' messages, oldest first.
  final List<AiTurn> turns;

  /// Notes the mediator left for this partner since they last looked.
  final List<String> advice;
}

/// What the server returned for one message.
class AiReply {
  /// Creates a reply.
  const AiReply({required this.sessionId, this.reply, this.flag});

  /// The session this message belongs to.
  final String sessionId;

  /// The AI's answer, or null when it was not sent (see [flag]).
  final String? reply;

  /// Why no answer was given, if none was.
  final AiFlag? flag;
}

/// Thrown when a free user tries to start a second session.
class AiUpgradeRequired implements Exception {
  /// Creates the exception.
  const AiUpgradeRequired();

  @override
  String toString() => 'AiUpgradeRequired';
}

/// Where a session stands (spec §2.4). Stored as `status` on the session.
enum AiPhase {
  /// Mediation is running.
  active,

  /// Both partners are writing and accepting apology letters.
  apology,

  /// Both partners accepted; the session is archived.
  resolved,
}

/// What one partner can see of an apology phase.
class AiSessionView {
  /// Creates the view.
  const AiSessionView({
    required this.phase,
    this.myLetter,
    this.partnerLetter,
    this.myAccepted = false,
    this.partnerAccepted = false,
  });

  /// Where the session stands.
  final AiPhase phase;

  /// This partner's letter, or null before they write it.
  final String? myLetter;

  /// The partner's letter, shown only once both letters are in.
  final String? partnerLetter;

  /// True once this partner has accepted.
  final bool myAccepted;

  /// True once the partner has accepted.
  final bool partnerAccepted;
}

/// One row of the session history.
class AiSessionSummary {
  /// Creates a history row.
  const AiSessionSummary({
    required this.sessionId,
    required this.phase,
    this.createdAt,
  });

  /// The session id.
  final String sessionId;

  /// Where the session stands.
  final AiPhase phase;

  /// When it started, or null while the server timestamp is pending.
  final DateTime? createdAt;
}

/// Thrown when the server refuses an apology step (for example, a letter that
/// is too short). [code] is the server's reason.
class AiApologyRefused implements Exception {
  /// Creates the exception.
  const AiApologyRefused(this.code);

  /// The server's reason code.
  final String code;

  @override
  String toString() => 'AiApologyRefused($code)';
}
