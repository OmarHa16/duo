import 'package:duo/core/localization/generated/app_localizations.dart';
import 'package:duo/features/ai/application/ai_chat_controller.dart';
import 'package:duo/features/ai/domain/ai_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

/// The couple's past problem-fixer sessions, newest first (spec §2.4).
final FutureProvider<List<AiSessionSummary>> aiHistoryProvider =
    FutureProvider.autoDispose<List<AiSessionSummary>>(
      (ref) => ref.watch(aiBackendProvider).history(),
    );

/// Lists the couple's AI sessions and how far each one got.
class AiHistoryScreen extends ConsumerWidget {
  /// Creates the history screen.
  const AiHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final history = ref.watch(aiHistoryProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.aiHistoryTitle)),
      body: history.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(child: Text(l10n.aiFailed)),
        data: (sessions) {
          if (sessions.isEmpty) return Center(child: Text(l10n.aiHistoryEmpty));
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: sessions.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, index) =>
                _SessionTile(session: sessions[index]),
          );
        },
      ),
    );
  }
}

class _SessionTile extends StatelessWidget {
  const _SessionTile({required this.session});

  final AiSessionSummary session;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final created = session.createdAt;
    final when = created == null
        ? ''
        : DateFormat.yMMMd(locale).add_jm().format(created);
    return ListTile(
      tileColor: Theme.of(context).colorScheme.surfaceContainerHighest,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text(_phaseLabel(l10n, session.phase)),
      subtitle: when.isEmpty ? null : Text(when),
    );
  }

  String _phaseLabel(AppLocalizations l10n, AiPhase phase) {
    return switch (phase) {
      AiPhase.active => l10n.aiPhaseActive,
      AiPhase.apology => l10n.aiPhaseApology,
      AiPhase.resolved => l10n.aiPhaseResolved,
    };
  }
}
