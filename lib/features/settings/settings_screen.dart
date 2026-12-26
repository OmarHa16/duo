import 'package:duo/core/localization/app_locale_controller.dart';
import 'package:duo/core/localization/generated/app_localizations.dart';
import 'package:duo/core/theme/theme_mode_controller.dart';
import 'package:duo/core/widgets/duo_button.dart';
import 'package:duo/features/auth/application/session_controller.dart';
import 'package:duo/features/auth/domain/user_profile.dart';
import 'package:duo/features/settings/application/profile_photo.dart';
import 'package:duo/features/settings/presentation/profile_avatar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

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

/// An outlined button in the error color, for actions that cannot be undone.
class _DestructiveButton extends StatelessWidget {
  const _DestructiveButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: scheme.error,
          side: BorderSide(color: scheme.error),
          minimumSize: const Size.fromHeight(48),
        ),
        child: Text(label),
      ),
    );
  }
}

/// The Profile tab: your picture, name and birthday, then language and the
/// account actions. Unpair, log out and delete ask for confirmation first.
class SettingsScreen extends ConsumerWidget {
  /// Creates the profile screen.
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

  /// Saves [change] onto the signed-in user's profile.
  Future<void> _save(
    WidgetRef ref,
    UserProfile Function(UserProfile current) change,
  ) async {
    final current = ref.read(sessionProvider).profile;
    if (current == null) return;
    await ref.read(sessionProvider.notifier).saveProfile(change(current));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final profile = ref.watch(sessionProvider).profile;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.navProfile)),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          if (profile != null)
            _ProfileDetails(
              profile: profile,
              onChangePhoto: () async {
                final messenger = ScaffoldMessenger.of(context);
                try {
                  final photo = await pickProfilePhoto();
                  if (photo == null) return;
                  await _save(
                    ref,
                    (current) => current.copyWith(photoBase64: photo),
                  );
                } on PhotoTooLargeException {
                  messenger.showSnackBar(
                    SnackBar(content: Text(l10n.photoTooLarge)),
                  );
                }
              },
              onRemovePhoto: () =>
                  _save(ref, (current) => current.copyWith(clearPhoto: true)),
              onEditName: (name) =>
                  _save(ref, (current) => current.copyWith(displayName: name)),
              onEditBirthDate: (birth) =>
                  _save(ref, (current) => current.copyWith(birthDate: birth)),
            ),
          const SizedBox(height: 32),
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
          const SizedBox(height: 32),
          Text(
            l10n.settingsTheme,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          SegmentedButton<ThemeMode>(
            segments: [
              ButtonSegment(
                value: ThemeMode.system,
                label: Text(l10n.themeSystem),
              ),
              ButtonSegment(
                value: ThemeMode.light,
                label: Text(l10n.themeLight),
              ),
              ButtonSegment(value: ThemeMode.dark, label: Text(l10n.themeDark)),
            ],
            selected: {ref.watch(themeModeProvider)},
            onSelectionChanged: (selection) =>
                ref.read(themeModeProvider.notifier).setMode(selection.first),
          ),
          const SizedBox(height: 32),
          // Unpair and delete are destructive, so they use an outlined error
          // style. Only the reversible log out keeps the primary button.
          if (profile?.isPaired ?? false) ...[
            _DestructiveButton(
              label: l10n.settingsUnpair,
              onPressed: () async {
                final ok = await _confirm(
                  context,
                  body: l10n.settingsUnpairBody,
                  action: l10n.confirmUnpair,
                );
                if (!ok) return;
                await ref.read(sessionProvider.notifier).unpair();
                if (context.mounted) context.go('/home');
              },
            ),
            const SizedBox(height: 16),
          ],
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
          _DestructiveButton(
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

/// The picture, name and birthday block at the top of the Profile tab.
class _ProfileDetails extends StatelessWidget {
  const _ProfileDetails({
    required this.profile,
    required this.onChangePhoto,
    required this.onRemovePhoto,
    required this.onEditName,
    required this.onEditBirthDate,
  });

  final UserProfile profile;
  final Future<void> Function() onChangePhoto;
  final Future<void> Function() onRemovePhoto;
  final Future<void> Function(String name) onEditName;
  final Future<void> Function(DateTime birth) onEditBirthDate;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final birth = profile.birthDate;
    return Column(
      children: [
        Stack(
          alignment: Alignment.bottomRight,
          children: [
            ProfileAvatar(
              name: profile.displayName,
              photoBase64: profile.photoBase64,
              radius: 52,
            ),
            IconButton.filled(
              tooltip: l10n.settingsChangePhoto,
              icon: const Icon(Icons.camera_alt_outlined),
              onPressed: onChangePhoto,
            ),
          ],
        ),
        if (profile.photoBase64 != null)
          TextButton(
            onPressed: onRemovePhoto,
            child: Text(l10n.settingsRemovePhoto),
          ),
        const SizedBox(height: 16),
        ListTile(
          leading: const Icon(Icons.badge_outlined),
          title: Text(l10n.settingsName),
          subtitle: Text(profile.displayName),
          trailing: const Icon(Icons.edit_outlined),
          onTap: () => _editName(context),
        ),
        ListTile(
          leading: const Icon(Icons.cake_outlined),
          title: Text(l10n.settingsBirthday),
          subtitle: Text(
            birth == null ? '-' : birth.toIso8601String().split('T').first,
          ),
          trailing: const Icon(Icons.edit_outlined),
          onTap: () => _editBirthDate(context),
        ),
      ],
    );
  }

  Future<void> _editName(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final controller = TextEditingController(text: profile.displayName);
    final name = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final valid = isValidDisplayName(controller.text);
            return AlertDialog(
              title: Text(l10n.settingsName),
              content: TextField(
                controller: controller,
                autofocus: true,
                maxLength: 30,
                decoration: InputDecoration(
                  hintText: l10n.onboardingNameHint,
                  errorText: valid ? null : l10n.onboardingNameError,
                ),
                onChanged: (_) => setDialogState(() {}),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: Text(l10n.confirmCancel),
                ),
                FilledButton(
                  onPressed: valid
                      ? () =>
                            Navigator.of(dialogContext)
                                .pop(controller.text.trim())
                      : null,
                  child: Text(l10n.profileSave),
                ),
              ],
            );
          },
        );
      },
    );
    controller.dispose();
    if (name != null) await onEditName(name);
  }

  Future<void> _editBirthDate(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final now = DateTime.now();
    final messenger = ScaffoldMessenger.of(context);
    final picked = await showDatePicker(
      context: context,
      initialDate: profile.birthDate ?? DateTime(now.year - minimumAge),
      firstDate: DateTime(1900),
      lastDate: now,
    );
    if (picked == null) return;
    if (!isAtLeastAge(picked, now)) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.onboardingBirthAdultOnly)),
      );
      return;
    }
    await onEditBirthDate(picked);
  }
}
