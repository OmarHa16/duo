import 'package:duo/features/ai/application/ai_chat_controller.dart';
import 'package:duo/features/ai/domain/ai_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Minimum length of an apology letter; the server checks the same rule.
const int minApologyLetterChars = 80;

/// The apology phase as this partner sees it.
class AiApologyState {
  /// Creates the state.
  const AiApologyState({
    this.view,
    this.busy = false,
    this.refusal,
    this.failed = false,
  });

  /// What this partner can see, or null before the phase is loaded.
  final AiSessionView? view;

  /// True while a request is in flight.
  final bool busy;

  /// The server's reason for refusing the last step, if it refused.
  final String? refusal;

  /// True when the last step failed for an unexpected reason.
  final bool failed;

  /// Returns a copy with the given fields replaced.
  AiApologyState copyWith({
    AiSessionView? view,
    bool? busy,
    String? refusal,
    bool clearRefusal = false,
    bool? failed,
  }) {
    return AiApologyState(
      view: view ?? this.view,
      busy: busy ?? this.busy,
      refusal: clearRefusal ? null : (refusal ?? this.refusal),
      failed: failed ?? this.failed,
    );
  }
}

/// Runs the apology phase for the current session.
class AiApologyController extends Notifier<AiApologyState> {
  @override
  AiApologyState build() => const AiApologyState();

  /// Loads the phase for the current session, if there is one.
  Future<void> refresh() async {
    final sessionId = ref.read(aiChatProvider).sessionId;
    if (sessionId == null) return;
    await _run(() async {
      final view = await ref.read(aiBackendProvider).sessionView(sessionId);
      state = state.copyWith(view: view);
    });
  }

  /// Moves the session into the apology phase.
  Future<void> startApology() => _withSession((id) async {
    await ref.read(aiBackendProvider).startApology(id);
    await _reload(id);
  });

  /// Saves this partner's letter. Rejects short letters before the server.
  Future<void> submitLetter(String text) => _withSession((id) async {
    final letter = text.trim();
    if (letter.length < minApologyLetterChars) {
      state = state.copyWith(refusal: 'invalidLetter');
      return;
    }
    await ref.read(aiBackendProvider).submitLetter(id, letter);
    await _reload(id);
  });

  /// Accepts the partner's apology. Resolves the session once both accept.
  Future<void> acceptApology() => _withSession((id) async {
    await ref.read(aiBackendProvider).acceptApology(id);
    await _reload(id);
  });

  /// Forgets the phase, for when a new session starts.
  void clear() => state = const AiApologyState();

  Future<void> _withSession(
    Future<void> Function(String sessionId) action,
  ) async {
    final sessionId = ref.read(aiChatProvider).sessionId;
    if (sessionId == null || state.busy) return;
    await _run(() => action(sessionId));
  }

  Future<void> _reload(String sessionId) async {
    final view = await ref.read(aiBackendProvider).sessionView(sessionId);
    state = state.copyWith(view: view);
  }

  Future<void> _run(Future<void> Function() action) async {
    state = state.copyWith(busy: true, clearRefusal: true, failed: false);
    try {
      await action();
    } on AiApologyRefused catch (error) {
      state = state.copyWith(refusal: error.code);
    } on Exception {
      state = state.copyWith(failed: true);
    } finally {
      state = state.copyWith(busy: false);
    }
  }
}

/// The apology phase controller.
final aiApologyProvider = NotifierProvider<AiApologyController, AiApologyState>(
  AiApologyController.new,
);
