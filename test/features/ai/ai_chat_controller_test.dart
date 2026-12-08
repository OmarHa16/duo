import 'package:duo/features/ai/application/ai_chat_controller.dart';
import 'package:duo/features/ai/data/ai_backend.dart';
import 'package:duo/features/ai/data/in_memory_ai_backend.dart';
import 'package:duo/features/ai/domain/ai_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Returns a fixed answer, for tests of the flag handling.
class FlaggingBackend extends InMemoryAiBackend {
  FlaggingBackend(this.flag);

  final AiFlag flag;

  @override
  Future<AiReply> mediate({required String message, String? sessionId}) async {
    return AiReply(sessionId: 'session-1', flag: flag);
  }
}

/// Fails in an unexpected way, to check the controller recovers.
class BrokenBackend extends InMemoryAiBackend {
  @override
  Future<AiReply> mediate({required String message, String? sessionId}) async {
    throw Exception('network down');
  }
}

ProviderContainer _container(AiBackend backend) {
  return ProviderContainer(
    overrides: [aiBackendProvider.overrideWithValue(backend)],
  );
}

void main() {
  test('a sent message gets the AI reply and typing stops', () async {
    final container = _container(InMemoryAiBackend());
    addTearDown(container.dispose);

    await container
        .read(aiChatProvider.notifier)
        .send('We argued about the dishes');

    final state = container.read(aiChatProvider);
    expect(state.turns.map((turn) => turn.role), [AiRole.user, AiRole.ai]);
    expect(state.typing, isFalse);
    expect(state.sessionId, 'session-1');
  });

  test('blank text is ignored and sends nothing', () async {
    final container = _container(InMemoryAiBackend());
    addTearDown(container.dispose);

    await container.read(aiChatProvider.notifier).send('   ');

    expect(container.read(aiChatProvider).turns, isEmpty);
  });

  test('a free user is blocked from starting a second session', () async {
    final backend = InMemoryAiBackend();
    final first = _container(backend);
    addTearDown(first.dispose);
    await first.read(aiChatProvider.notifier).send('first session');

    final second = _container(backend);
    addTearDown(second.dispose);
    await second.read(aiChatProvider.notifier).send('a fresh session?');

    final state = second.read(aiChatProvider);
    expect(state.upgradeRequired, isTrue);
    expect(state.turns, isEmpty);
  });

  test('a premium user keeps going without limit', () async {
    final container = _container(InMemoryAiBackend(isPremium: true));
    addTearDown(container.dispose);

    await container.read(aiChatProvider.notifier).send('one');
    await container.read(aiChatProvider.notifier).send('two');

    expect(container.read(aiChatProvider).turns, hasLength(4));
  });

  test('a crisis flag adds no AI reply and shows the crisis state', () async {
    final container = _container(FlaggingBackend(AiFlag.crisis));
    addTearDown(container.dispose);

    await container.read(aiChatProvider.notifier).send('I feel hopeless');

    final state = container.read(aiChatProvider);
    expect(state.flag, AiFlag.crisis);
    expect(state.turns.where((turn) => turn.role == AiRole.ai), isEmpty);
  });

  test(
    'an unexpected failure stops typing and marks the chat failed',
    () async {
      final container = _container(BrokenBackend());
      addTearDown(container.dispose);

      await container.read(aiChatProvider.notifier).send('hello');

      final state = container.read(aiChatProvider);
      expect(state.typing, isFalse);
      expect(state.failed, isTrue);
    },
  );
}
