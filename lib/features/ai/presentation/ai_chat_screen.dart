import 'dart:async';

import 'package:duo/core/localization/generated/app_localizations.dart';
import 'package:duo/core/router/app_router.dart';
import 'package:duo/core/widgets/duo_card.dart';
import 'package:duo/features/ai/application/ai_apology_controller.dart';
import 'package:duo/features/ai/application/ai_chat_controller.dart';
import 'package:duo/features/ai/domain/ai_models.dart';
import 'package:duo/features/ai/presentation/ai_apology_view.dart';
import 'package:duo/features/settings/presentation/profile_avatar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// The problem fixer chat (spec §2.10, Section 6). Messages go through the
/// server; this screen only shows the conversation and its flags.
class AiChatScreen extends ConsumerStatefulWidget {
  /// Creates the chat screen.
  const AiChatScreen({super.key});

  @override
  ConsumerState<AiChatScreen> createState() => _AiChatScreenState();
}

class _AiChatScreenState extends ConsumerState<AiChatScreen> {
  final TextEditingController _input = TextEditingController();

  @override
  void initState() {
    super.initState();
    unawaited(ref.read(aiApologyProvider.notifier).refresh());
    unawaited(ref.read(aiChatProvider.notifier).load());
  }

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _send() {
    final text = _input.text;
    if (text.trim().isEmpty) return;
    _input.clear();
    final notifier = ref.read(aiChatProvider.notifier);
    unawaited(
      notifier.send(text).then((_) {
        // Give the text back when the session was blocked, so it isn't lost.
        if (!mounted) return;
        if (ref.read(aiChatProvider).upgradeRequired) _input.text = text;
      }),
    );
  }

  Widget _chatBody(BuildContext context, AiChatState state) {
    final l10n = AppLocalizations.of(context);
    final canApologize =
        state.sessionId != null &&
        !state.typing &&
        state.turns.any((turn) => turn.role == AiRole.ai);
    return Column(
      children: [
        Expanded(child: _Conversation(state: state)),
        if (canApologize)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: () =>
                    ref.read(aiApologyProvider.notifier).startApology(),
                child: Text(l10n.aiWriteLetters),
              ),
            ),
          ),
        _Composer(controller: _input, onSend: _send, sending: state.typing),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(aiChatProvider);
    final phase = ref.watch(aiApologyProvider).view?.phase;
    final inApology = phase != null && phase != AiPhase.active;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.aiTitle),
        actions: [
          IconButton(
            tooltip: l10n.aiHistoryTooltip,
            icon: const Icon(Icons.history),
            onPressed: () => context.push(AppRoutes.aiHistory),
          ),
          const ProfileAvatarAction(),
        ],
      ),
      body: inApology ? const ApologyPhaseView() : _chatBody(context, state),
    );
  }
}

class _Conversation extends StatelessWidget {
  const _Conversation({required this.state});

  final AiChatState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final children = <Widget>[
      if (state.turns.isEmpty) Text(l10n.aiIntro),
      for (final turn in state.turns) _Bubble(turn: turn),
      if (state.typing)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Text(l10n.aiTyping),
        ),
      if (state.flag == AiFlag.crisis) _Notice(text: l10n.aiCrisisBody),
      if (state.flag == AiFlag.safety) _Notice(text: l10n.aiSafetyBody),
      if (state.upgradeRequired) _UpgradeCard(onDismiss: () {}),
      if (state.failed) Text(l10n.aiFailed),
    ];
    return ListView(padding: const EdgeInsets.all(16), children: children);
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.turn});

  final AiTurn turn;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isUser = turn.role == AiRole.user;
    final scheme = Theme.of(context).colorScheme;
    final (background, foreground) = turn.isAdvice
        ? (scheme.tertiaryContainer, scheme.onTertiaryContainer)
        : isUser
        ? (scheme.primaryContainer, scheme.onPrimaryContainer)
        : (scheme.surfaceContainerHighest, scheme.onSurface);
    final labelStyle = Theme.of(context).textTheme.labelSmall
        ?.copyWith(color: foreground);
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (turn.isAdvice) Text(l10n.aiAdviceLabel, style: labelStyle),
            if (isUser && !turn.isMine && turn.authorName.isNotEmpty)
              Text(turn.authorName, style: labelStyle),
            Text(
              turn.text,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: foreground),
            ),
          ],
        ),
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: DuoCard(child: Text(text)),
    );
  }
}

class _UpgradeCard extends StatelessWidget {
  const _UpgradeCard({required this.onDismiss});

  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: DuoCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.aiUpgradeTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(l10n.aiUpgradeBody),
            Align(
              alignment: Alignment.centerRight,
              child: Wrap(
                spacing: 8,
                children: [
                  TextButton(
                    onPressed: onDismiss,
                    child: Text(l10n.aiUpgradeAction),
                  ),
                  FilledButton(
                    onPressed: () => context.push(AppRoutes.paywall),
                    child: Text(l10n.aiGoPremium),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Composer extends StatelessWidget {
  const _Composer({
    required this.controller,
    required this.onSend,
    required this.sending,
  });

  final TextEditingController controller;
  final VoidCallback onSend;
  final bool sending;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                minLines: 1,
                maxLines: 4,
                // The keyboard's action key sends, as the send button does.
                // Without this, Enter adds a newline in this multi-line field.
                textInputAction: TextInputAction.send,
                onSubmitted: sending ? null : (_) => onSend(),
                decoration: InputDecoration(hintText: l10n.aiInputHint),
              ),
            ),
            IconButton(
              tooltip: l10n.aiSend,
              onPressed: sending ? null : onSend,
              icon: const Icon(Icons.send),
            ),
          ],
        ),
      ),
    );
  }
}
