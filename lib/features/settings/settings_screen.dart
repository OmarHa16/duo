import 'package:duo/core/localization/app_locale_controller.dart';
import 'package:duo/core/localization/generated/app_localizations.dart';
import 'package:duo/core/widgets/duo_button.dart';
import 'package:duo/features/auth/application/session_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Language names shown in their own language, so they stay readable
/// whichever language is active.
const Map<String, String> _endonyms = {
  'en': 'English',
  'es': 'Español',
  'fr': 'Français',
  'hi': 'हिन्दी',
  'zh_Hans': '简体中文',
  'ar': 'العربية',
};

/// Settings shell. Unpair and log out both ask for confirmation first.
/// Backup and support come in Section 8.
class SettingsScreen extends ConsumerWidget {
  /// Creates the settings screen.
  const SettingsScreen({super.key});

  Future<bool> _confirm(
    BuildContext context, {
    required String body,
    required String action,
  }) async {
    final l10n = AppLocalizations.of(context);
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.confirmCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(action),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            l10n.settingsLanguage,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final locale in AppLocales.supported)
                ChoiceChip(
                  label: Text(
                    _endonyms[AppLocales.keyOf(locale)] ?? locale.languageCode,
                  ),
                  selected:
                      AppLocales.keyOf(locale) ==
                      AppLocales.keyOf(ref.watch(appLocaleProvider)),
                  onSelected: (_) =>
                      ref.read(appLocaleProvider.notifier).setLocale(locale),
                ),
            ],
          ),
          const SizedBox(height: 24),
          DuoButton(
            label: l10n.settingsUnpair,
            onPressed: () async {
              final ok = await _confirm(
                context,
                body: l10n.settingsUnpairBody,
                action: l10n.confirmUnpair,
              );
              if (ok) await ref.read(sessionProvider.notifier).unpair();
            },
          ),
          const SizedBox(height: 16),
          DuoButton(
            label: l10n.settingsLogout,
            onPressed: () async {
              final ok = await _confirm(
                context,
                body: l10n.settingsLogoutBody,
                action: l10n.confirmLogout,
              );
              if (ok) await ref.read(sessionProvider.notifier).signOut();
            },
          ),
          const SizedBox(height: 16),
          DuoButton(
            label: l10n.settingsDeleteAccount,
            onPressed: () async {
              final ok = await _confirm(
                context,
                body: l10n.settingsDeleteAccountBody,
                action: l10n.confirmDeleteAccount,
              );
              if (ok) {
                await ref.read(sessionProvider.notifier).deleteAccount();
              }
            },
          ),
        ],
      ),
    );
  }
}
