import 'package:duo/features/ai/data/ai_backend.dart';
import 'package:duo/features/ai/domain/ai_models.dart';

/// A local stand-in for the server. It applies the same session rule as the
/// server so the app can run without Firebase. The partner is simulated: their
/// letter appears once yours is in, and they accept once you do.
class InMemoryAiBackend implements AiBackend {
  /// Creates the stand-in.
  InMemoryAiBackend({this.isPremium = false});

  /// Whether the couple is premium (unlimited sessions).
  final bool isPremium;

  int _sessionCount = 0;
  final Map<String, AiPhase> _phases = {};
  final Map<String, String> _myLetters = {};
  final Map<String, bool> _myAccepted = {};

  @override
  Future<AiReply> mediate({required String message, String? sessionId}) async {
    var id = sessionId;
    if (id == null) {
      if (!isPremium && _sessionCount >= 1) throw const AiUpgradeRequired();
      _sessionCount++;
      id = 'session-$_sessionCount';
      _phases[id] = AiPhase.active;
    }
    return AiReply(
      sessionId: id,
      reply: 'Let us slow down and hear each other.',
    );
  }

  @override
  Future<AiCurrentSession> currentSession() async {
    return const AiCurrentSession();
  }

  @override
  Future<void> startApology(String sessionId) async {
    _phases[sessionId] = AiPhase.apology;
  }

  @override
  Future<void> submitLetter(String sessionId, String letter) async {
    _myLetters[sessionId] = letter;
  }

  @override
  Future<void> acceptApology(String sessionId) async {
    _myAccepted[sessionId] = true;
    _phases[sessionId] = AiPhase.resolved;
  }

  @override
  Future<AiSessionView> sessionView(String sessionId) async {
    final mine = _myLetters[sessionId];
    final phase = _phases[sessionId] ?? AiPhase.active;
    return AiSessionView(
      phase: phase,
      myLetter: mine,
      partnerLetter: mine == null ? null : 'Thank you for writing this.',
      myAccepted: _myAccepted[sessionId] ?? false,
      partnerAccepted: _myAccepted[sessionId] ?? false,
    );
  }

  @override
  Future<List<AiSessionSummary>> history() async {
    return [
      for (final entry in _phases.entries.toList().reversed)
        AiSessionSummary(sessionId: entry.key, phase: entry.value),
    ];
  }
}
