import 'package:duo/features/ai/domain/ai_models.dart';

/// Talks to the server for the problem fixer. The server decides the session
/// rule and screens the text; the client never calls the model directly.
abstract interface class AiBackend {
  /// Sends [message]. Pass [sessionId] to continue a session, or null to start
  /// one. Throws [AiUpgradeRequired] when a free user has used their session.
  Future<AiReply> mediate({required String message, String? sessionId});

  /// Loads the couple's shared active session and this partner's new notes.
  /// Reading the notes marks them as seen.
  Future<AiCurrentSession> currentSession();

  /// Moves [sessionId] into the apology phase.
  Future<void> startApology(String sessionId);

  /// Saves this partner's apology letter.
  Future<void> submitLetter(String sessionId, String letter);

  /// Accepts the partner's apology. Resolves the session once both accept.
  Future<void> acceptApology(String sessionId);

  /// Loads what this partner can see of the apology phase.
  Future<AiSessionView> sessionView(String sessionId);

  /// Lists the couple's sessions, newest first.
  Future<List<AiSessionSummary>> history();
}
