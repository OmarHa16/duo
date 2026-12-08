import 'package:duo/features/ai/application/ai_apology_controller.dart';
import 'package:duo/features/ai/application/ai_chat_controller.dart';
import 'package:duo/features/ai/data/in_memory_ai_backend.dart';
import 'package:duo/features/ai/domain/ai_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Refuses the apology phase the way the server would.
class RefusingBackend extends InMemoryAiBackend {
  RefusingBackend(this.code);

  final String code;

  @override
  Future<void> startApology(String sessionId) async {
    throw AiApologyRefused(code);
  }
}

ProviderContainer _container(InMemoryAiBackend backend) {
  return ProviderContainer(
    overrides: [aiBackendProvider.overrideWithValue(backend)],
  );
}

/// Sends one message so the chat has a session and an AI reply.
Future<void> _resolveOnce(ProviderContainer container) async {
  await container.read(aiChatProvider.notifier).send('We argued about dinner.');
}

final String _longLetter = 'I am sorry for how I spoke to you. ' * 3;

void main() {
  test('starting an apology needs a session first', () async {
    final container = _container(InMemoryAiBackend());
    addTearDown(container.dispose);

    await container.read(aiApologyProvider.notifier).startApology();

    expect(container.read(aiApologyProvider).view, isNull);
  });

  test(
    'starting an apology moves the session into the apology phase',
    () async {
      final container = _container(InMemoryAiBackend());
      addTearDown(container.dispose);
      await _resolveOnce(container);

      await container.read(aiApologyProvider.notifier).startApology();

      expect(container.read(aiApologyProvider).view?.phase, AiPhase.apology);
    },
  );

  test('a server refusal is kept as the reason, not as a failure', () async {
    final container = _container(RefusingBackend('noResolution'));
    addTearDown(container.dispose);
    await _resolveOnce(container);

    await container.read(aiApologyProvider.notifier).startApology();

    final state = container.read(aiApologyProvider);
    expect(state.refusal, 'noResolution');
    expect(state.failed, isFalse);
  });

  test('a letter under 80 characters is refused before the server', () async {
    final container = _container(InMemoryAiBackend());
    addTearDown(container.dispose);
    await _resolveOnce(container);
    await container.read(aiApologyProvider.notifier).startApology();

    await container.read(aiApologyProvider.notifier).submitLetter('Sorry.');

    final state = container.read(aiApologyProvider);
    expect(state.refusal, 'invalidLetter');
    expect(state.view?.myLetter, isNull);
  });

  test('the partner letter appears only after mine is in', () async {
    final container = _container(InMemoryAiBackend());
    addTearDown(container.dispose);
    await _resolveOnce(container);
    final notifier = container.read(aiApologyProvider.notifier);
    await notifier.startApology();

    await notifier.submitLetter(_longLetter);

    final view = container.read(aiApologyProvider).view;
    expect(view?.myLetter, _longLetter.trim());
    expect(view?.partnerLetter, isNotNull);
  });

  test('accepting resolves the session', () async {
    final container = _container(InMemoryAiBackend());
    addTearDown(container.dispose);
    await _resolveOnce(container);
    final notifier = container.read(aiApologyProvider.notifier);
    await notifier.startApology();
    await notifier.submitLetter(_longLetter);

    await notifier.acceptApology();

    expect(container.read(aiApologyProvider).view?.phase, AiPhase.resolved);
  });
}
