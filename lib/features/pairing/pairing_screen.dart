import 'dart:async';

import 'package:duo/core/localization/generated/app_localizations.dart';
import 'package:duo/core/widgets/duo_button.dart';
import 'package:duo/core/widgets/duo_card.dart';
import 'package:duo/core/widgets/time_gradient_background.dart';
import 'package:duo/features/auth/application/session_controller.dart';
import 'package:duo/features/auth/data/duo_backend.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Shows your pairing code with a countdown, and lets you enter a partner's
/// code. Nothing is written until the partner's details are confirmed.
class PairingScreen extends ConsumerStatefulWidget {
  /// Creates the pairing screen.
  const PairingScreen({super.key});

  @override
  ConsumerState<PairingScreen> createState() => _PairingScreenState();
}

class _PairingScreenState extends ConsumerState<PairingScreen> {
  final _enterController = TextEditingController();
  PairingCode? _code;
  Timer? _ticker;
  PairingErrorKind? _error;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
    unawaited(_generate());
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _enterController.dispose();
    super.dispose();
  }

  String? get _uid => ref.read(sessionProvider).uid;

  Future<void> _generate() async {
    final uid = _uid;
    if (uid == null) return;
    setState(() => _busy = true);
    try {
      final code = await ref.read(duoBackendProvider).createPairingCode(uid);
      if (mounted) setState(() => _code = code);
    } on PairingException catch (e) {
      if (mounted) setState(() => _error = e.kind);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Duration _remaining() {
    final code = _code;
    if (code == null) return Duration.zero;
    final left = code.expiresAt.difference(ref.read(clockProvider)());
    return left.isNegative ? Duration.zero : left;
  }

  Future<void> _enterPartnerCode() async {
    final uid = _uid;
    if (uid == null) return;
    final typed = _enterController.text.trim();
    setState(() {
      _error = null;
      _busy = true;
    });
    try {
      final preview = await ref
          .read(duoBackendProvider)
          .lookupPairingCode(typed, uid);
      if (!mounted) return;
      final l10n = AppLocalizations.of(context);
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(l10n.pairingConfirmTitle(preview.ownerName)),
          content: Text(l10n.pairingConfirmBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.pairingDecline),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(l10n.pairingConfirm),
            ),
          ],
        ),
      );
      // Declining stops here: no pairing is written.
      if (confirmed != true) return;
      await ref.read(duoBackendProvider).confirmPairing(preview.code, uid);
      // The session refresh flips the profile to paired; the router then
      // moves the user to Home.
      await ref.read(sessionProvider.notifier).refreshProfile();
    } on PairingException catch (e) {
      if (mounted) setState(() => _error = e.kind);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _messageFor(AppLocalizations l10n, PairingErrorKind kind) {
    return switch (kind) {
      PairingErrorKind.notFound => l10n.pairingErrorNotFound,
      PairingErrorKind.expired => l10n.pairingErrorExpired,
      PairingErrorKind.ownCode => l10n.pairingErrorOwnCode,
      PairingErrorKind.alreadyPaired => l10n.pairingErrorAlreadyPaired,
    };
  }

  String _format(Duration d) {
    final minutes = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final remaining = _remaining();
    final expired = _code != null && remaining == Duration.zero;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.pairingTitle)),
      body: TimeGradientBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              DuoCard(
                semanticLabel: l10n.pairingYourCode,
                child: Column(
                  children: [
                    Text(l10n.pairingYourCode, style: textTheme.labelLarge),
                    const SizedBox(height: 8),
                    SelectableText(
                      _code?.code ?? '------',
                      style: textTheme.displaySmall?.copyWith(
                        letterSpacing: 6,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (expired)
                      Text(
                        l10n.pairingExpired,
                        style: TextStyle(color: colors.error),
                      )
                    else
                      Text(l10n.pairingExpiresIn(_format(remaining))),
                    if (expired) ...[
                      const SizedBox(height: 12),
                      DuoButton(
                        label: l10n.pairingNewCode,
                        onPressed: _busy ? null : _generate,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 24),
              DuoCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(l10n.pairingEnterTitle, style: textTheme.titleMedium),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _enterController,
                      textCapitalization: TextCapitalization.characters,
                      decoration: InputDecoration(
                        hintText: l10n.pairingEnterHint,
                      ),
                    ),
                    const SizedBox(height: 12),
                    DuoButton(
                      label: l10n.pairingEnterButton,
                      onPressed: _busy ? null : _enterPartnerCode,
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        _messageFor(l10n, _error!),
                        style: TextStyle(color: colors.error),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
