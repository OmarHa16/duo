import 'package:duo/core/localization/generated/app_localizations.dart';
import 'package:duo/core/widgets/duo_card.dart';
import 'package:duo/features/ai/application/ai_apology_controller.dart';
import 'package:duo/features/ai/application/ai_chat_controller.dart';
import 'package:duo/features/ai/domain/ai_models.dart';
import 'package:duo/features/ai/presentation/confetti_burst.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The apology phase (spec §2.4): each partner writes a letter, both are
/// revealed together, and both must accept before the session resolves.
class ApologyPhaseView extends ConsumerStatefulWidget {
  /// Creates the view.
  const ApologyPhaseView({super.key});

  @override
  ConsumerState<ApologyPhaseView> createState() => _ApologyPhaseViewState();
}

class _ApologyPhaseViewState extends ConsumerState<ApologyPhaseView> {
  final TextEditingController _letter = TextEditingController();

  @override
  void dispose() {
    _letter.dispose();
    super.dispose();
  }

  Future<void> _refresh() => ref.read(aiApologyProvider.notifier).refresh();

  @override
  Widget build(BuildContext context) {
    final apology = ref.watch(aiApologyProvider);
    final view = apology.view;
    if (view == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (view.phase == AiPhase.resolved) {
      return const _ResolvedView();
    }
    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (view.myLetter == null)
            _LetterForm(controller: _letter, busy: apology.busy)
          else if (view.partnerLetter == null)
            _Waiting(text: AppLocalizations.of(context).aiLetterWaiting)
          else
            _PartnerLetter(view: view, busy: apology.busy),
          if (apology.refusal != null) _Refusal(code: apology.refusal!),
          if (apology.failed) Text(AppLocalizations.of(context).aiFailed),
        ],
      ),
    );
  }
}

class _LetterForm extends ConsumerWidget {
  const _LetterForm({required this.controller, required this.busy});

  final TextEditingController controller;
  final bool busy;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return DuoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.aiLetterIntro),
          const SizedBox(height: 12),
          TextField(
            controller: controller,
            minLines: 4,
            maxLines: 10,
            maxLength: 2000,
            decoration: InputDecoration(
              labelText: l10n.aiLetterHint,
              helperText: l10n.aiLetterMinimum,
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton(
              onPressed: busy
                  ? null
                  : () => ref
                        .read(aiApologyProvider.notifier)
                        .submitLetter(controller.text),
              child: Text(l10n.aiLetterSubmit),
            ),
          ),
        ],
      ),
    );
  }
}

class _Waiting extends StatelessWidget {
  const _Waiting({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return DuoCard(child: Text(text));
  }
}

/// The partner's letter, full width, with the single accept action.
class _PartnerLetter extends ConsumerWidget {
  const _PartnerLetter({required this.view, required this.busy});

  final AiSessionView view;
  final bool busy;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DuoCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.aiPartnerLetterTitle, style: textTheme.titleMedium),
              const SizedBox(height: 12),
              Text(view.partnerLetter ?? '', style: textTheme.bodyLarge),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (view.myAccepted)
          _Waiting(text: l10n.aiAcceptedWaiting)
        else
          FilledButton(
            onPressed: busy ? null : () => _confirmAccept(context, ref),
            child: Text(l10n.aiAcceptApology),
          ),
      ],
    );
  }

  /// Shows the transparency notice (spec §2.4) before accepting.
  Future<void> _confirmAccept(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final accepted = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.aiAcceptWarningTitle),
        content: Text(l10n.aiAcceptWarning),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.aiCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.aiAcceptConfirm),
          ),
        ],
      ),
    );
    if (accepted == true) {
      await ref.read(aiApologyProvider.notifier).acceptApology();
    }
  }
}

class _ResolvedView extends ConsumerWidget {
  const _ResolvedView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    return Stack(
      children: [
        Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.6, end: 1),
                  duration: const Duration(milliseconds: 700),
                  curve: Curves.elasticOut,
                  builder: (context, scale, child) =>
                      Transform.scale(scale: scale, child: child),
                  child: Icon(
                    Icons.favorite,
                    size: 72,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 16),
                Text(l10n.aiResolvedTitle, style: textTheme.headlineSmall),
                const SizedBox(height: 8),
                Text(l10n.aiResolvedBody, textAlign: TextAlign.center),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: () {
                    ref.read(aiApologyProvider.notifier).clear();
                    ref.read(aiChatProvider.notifier).reset();
                  },
                  child: Text(l10n.aiNewSession),
                ),
              ],
            ),
          ),
        ),
        const Positioned.fill(child: ConfettiBurst()),
      ],
    );
  }
}

class _Refusal extends StatelessWidget {
  const _Refusal({required this.code});

  final String code;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = switch (code) {
      'invalidLetter' => l10n.aiLetterTooShort,
      'noResolution' => l10n.aiNeedsReply,
      'lettersIncomplete' || 'letterAlreadySent' => l10n.aiLetterWaiting,
      _ => l10n.aiFailed,
    };
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Text(
        text,
        style: TextStyle(color: Theme.of(context).colorScheme.error),
      ),
    );
  }
}
