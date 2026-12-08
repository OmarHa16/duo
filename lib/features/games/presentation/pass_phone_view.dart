import 'package:duo/core/localization/generated/app_localizations.dart';
import 'package:duo/core/widgets/duo_button.dart';
import 'package:flutter/material.dart';

/// Full-screen prompt that hands the phone to the other partner. Both games
/// are played on one phone, so this step keeps answers private.
class PassPhoneView extends StatelessWidget {
  /// Creates the handoff view. [onReady] runs when the partner is ready.
  const PassPhoneView({required this.onReady, super.key});

  /// Called when the partner taps "I'm ready".
  final VoidCallback onReady;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.phone_iphone, size: 64),
            const SizedBox(height: 24),
            Text(
              l10n.gamesPassPhone,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 32),
            DuoButton(label: l10n.gamesReady, onPressed: onReady),
          ],
        ),
      ),
    );
  }
}
