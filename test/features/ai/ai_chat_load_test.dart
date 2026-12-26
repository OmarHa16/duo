import 'package:duo/features/ai/application/ai_chat_controller.dart';
import 'package:duo/features/ai/data/ai_backend.dart';
import 'package:duo/features/ai/domain/ai_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// A backend whose shared session is set by each test.
class _SharedBackend implements AiBackend {
  _SharedBackend(this.current);

  AiCurrentSession current;
  int loads = 0;

  @override
  Future<AiCurrentSession> currentSession() async {
    loads++;
    return current;
  }

  @override
  Future<AiReply> mediate({required String message, String? sessionId}) async {
    return AiReply(sessionId: sessionId ?? 'new', reply: 'Reply to $message');
  }

  @override
  Future<void> startApology(String sessionId) async {}

  @override
  Future<void> submitLetter(String sessionId, String letter) async {}

  @override
  Future<void> acceptApology(String sessionId) async {}

  @override
  Future<AiSessionView> sessionView(String sessionId) async =>
      const AiSessionView(phase: AiPhase.active);

  @override
  Future<List<AiSessionSummary>> history() async => const [];
}

ProviderContainer _container(AiBackend backend) {
  final container = ProviderContainer(
    overrides: [aiBackendProvider.overrideWithValue(backend)],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  test('loads the shared session and both partners messages', () async {
    final backend = _SharedBackend(
      const AiCurrentSession(
        sessionId: 'shared-1',
        turns: [
          AiTurn(role: AiRole.user, text: 'I miss you'),
          AiTurn(
            role: AiRole.user,
            text: 'Me too',
            authorName: 'Layla',
            isMine: false,
          ),
        ],
      ),
    );
    final container = _container(backend);

    await container.read(aiChatProvider.notifier).load();

    final state = container.read(aiChatProvider);
    expect(state.sessionId, 'shared-1');
    expect(state.turns.map((turn) => turn.text), ['I miss you', 'Me too']);
    expect(state.turns.last.authorName, 'Layla');
    expect(state.turns.last.isMine, isFalse);
  });

  test('adds the mediator notes as advice turns', () async {
    final backend = _SharedBackend(
      const AiCurrentSession(
        sessionId: 's',
        advice: ['Call them tonight and say you miss them.'],
      ),
    );
    final container = _container(backend);

    await container.read(aiChatProvider.notifier).load();

    final turn = container.read(aiChatProvider).turns.single;
    expect(turn.isAdvice, isTrue);
    expect(turn.role, AiRole.ai);
    expect(turn.text, 'Call them tonight and say you miss them.');
  });

  test('a message sent after loading continues the shared session', () async {
    final backend = _SharedBackend(
      const AiCurrentSession(sessionId: 'shared-1'),
    );
    final container = _container(backend);
    await container.read(aiChatProvider.notifier).load();

    await container.read(aiChatProvider.notifier).send('Hello');

    expect(container.read(aiChatProvider).sessionId, 'shared-1');
  });

  test('does not reload over a chat that already has messages', () async {
    final backend = _SharedBackend(
      const AiCurrentSession(sessionId: 'shared-1'),
    );
    final container = _container(backend);
    final notifier = container.read(aiChatProvider.notifier);
    await notifier.load();
    await notifier.send('Hello');

    await notifier.load();

    expect(backend.loads, 1);
  });
}
