import 'package:duo/features/ai/data/ai_backend.dart';
import 'package:duo/features/ai/data/in_memory_ai_backend.dart';
import 'package:duo/features/ai/domain/ai_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Where the mediation chat stands.
class AiChatState {
  /// Creates a chat state.
  const AiChatState({
    this.turns = const [],
    this.sessionId,
    this.typing = false,
    this.flag,
    this.upgradeRequired = false,
    this.failed = false,
  });

  /// The conversation so far, oldest first.
  final List<AiTurn> turns;

  /// The current session, or null before the first message.
  final String? sessionId;

  /// True while the AI is answering.
  final bool typing;

  /// The reason the AI stopped on the last message, if it did.
  final AiFlag? flag;

  /// True when a free user has no session left.
  final bool upgradeRequired;

  /// True when the last message could not be sent for an unexpected reason.
  final bool failed;

  /// Returns a copy with the given fields replaced.
  AiChatState copyWith({
    List<AiTurn>? turns,
    String? sessionId,
    bool? typing,
    AiFlag? flag,
    bool clearFlag = false,
    bool? upgradeRequired,
    bool? failed,
  }) {
    return AiChatState(
      turns: turns ?? this.turns,
      sessionId: sessionId ?? this.sessionId,
      typing: typing ?? this.typing,
      flag: clearFlag ? null : (flag ?? this.flag),
      upgradeRequired: upgradeRequired ?? this.upgradeRequired,
      failed: failed ?? this.failed,
    );
  }
}

/// Runs the mediation chat: sends messages, tracks typing and the flags.
class AiChatController extends Notifier<AiChatState> {
  @override
  AiChatState build() => const AiChatState();

  /// Forgets the conversation so the next message starts a new session.
  void reset() => state = const AiChatState();

  /// Loads the couple's shared session, so both partners continue one
  /// conversation, and adds any notes the mediator left for this partner.
  /// Does nothing when this chat already has messages.
  Future<void> load() async {
    if (state.turns.isNotEmpty || state.typing) return;
    final backend = ref.read(aiBackendProvider);
    try {
      final current = await backend.currentSession();
      if (state.turns.isNotEmpty || state.typing) return;
      state = state.copyWith(
        sessionId: current.sessionId,
        turns: [
          ...current.turns,
          for (final note in current.advice)
            AiTurn(role: AiRole.ai, text: note, isAdvice: true),
        ],
      );
    } on Exception {
      state = state.copyWith(failed: true);
    }
  }

  /// Sends [text]. Blank text is ignored, and nothing is sent while the AI is
  /// still answering.
  Future<void> send(String text) async {
    final message = text.trim();
    if (message.isEmpty || state.typing) return;
    final backend = ref.read(aiBackendProvider);
    state = state.copyWith(
      turns: [
        ...state.turns,
        AiTurn(role: AiRole.user, text: message),
      ],
      typing: true,
      clearFlag: true,
      upgradeRequired: false,
      failed: false,
    );
    try {
      final reply = await backend.mediate(
        message: message,
        sessionId: state.sessionId,
      );
      _applyReply(reply);
    } on AiUpgradeRequired {
      // The message was never sent, so take it back out of the chat.
      state = state.copyWith(
        turns: state.turns.sublist(0, state.turns.length - 1),
        typing: false,
        upgradeRequired: true,
      );
    } on Exception {
      state = state.copyWith(typing: false, failed: true);
    }
  }

  void _applyReply(AiReply reply) {
    final text = reply.reply;
    state = state.copyWith(
      sessionId: reply.sessionId,
      typing: false,
      flag: reply.flag,
      turns: text == null
          ? state.turns
          : [...state.turns, AiTurn(role: AiRole.ai, text: text)],
    );
  }
}

/// The mediation backend in use. The Firebase implementation replaces this in
/// bootstrap; tests override it with fakes.
final aiBackendProvider = Provider<AiBackend>((ref) => InMemoryAiBackend());

/// The mediation chat.
final aiChatProvider = NotifierProvider<AiChatController, AiChatState>(
  AiChatController.new,
);
