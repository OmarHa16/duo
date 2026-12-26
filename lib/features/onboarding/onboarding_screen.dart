import 'dart:async';

import 'package:duo/core/localization/app_locale_controller.dart';
import 'package:duo/core/localization/generated/app_localizations.dart';
import 'package:duo/core/widgets/duo_button.dart';
import 'package:duo/core/widgets/time_gradient_background.dart';
import 'package:duo/features/auth/application/session_controller.dart';
import 'package:duo/features/auth/domain/user_profile.dart';
import 'package:duo/features/settings/application/profile_photo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Native names for the language picker. Autonyms are not translated.
const Map<String, String> _languageNames = {
  'en': 'English',
  'es': 'Español',
  'zh_Hans': '中文',
  'hi': 'हिन्दी',
  'fr': 'Français',
  'ar': 'العربية',
};

const int _stepCount = 5;

/// Five-step onboarding: name, birthday (18+), photo, language, consents.
class OnboardingScreen extends ConsumerStatefulWidget {
  /// Creates the onboarding flow.
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _nameController = TextEditingController();
  int _step = 0;
  DateTime? _birthDate;
  String? _photoBase64;
  bool _terms = false;
  bool _privacy = false;
  bool _saving = false;
  bool _showBirthError = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  bool get _canContinue {
    switch (_step) {
      case 0:
        return isValidDisplayName(_nameController.text);
      case 1:
        final birth = _birthDate;
        return birth != null && isAtLeastAge(birth, ref.read(clockProvider)());
      case 4:
        return _terms && _privacy;
      default:
        return true;
    }
  }

  Future<void> _pickBirthDate() async {
    final now = ref.read(clockProvider)();
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(now.year - minimumAge),
      firstDate: DateTime(1900),
      lastDate: now,
    );
    if (picked == null) return;
    setState(() {
      _birthDate = picked;
      _showBirthError = !isAtLeastAge(picked, now);
    });
  }

  Future<void> _pickPhoto() async {
    final l10n = AppLocalizations.of(context);
    try {
      final photo = await pickProfilePhoto();
      if (photo == null || !mounted) return;
      setState(() => _photoBase64 = photo);
    } on PhotoTooLargeException {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.photoTooLarge)));
    }
  }

  Future<void> _next() async {
    if (_step < _stepCount - 1) {
      setState(() => _step++);
      return;
    }
    setState(() => _saving = true);
    final session = ref.read(sessionProvider);
    final uid = session.uid;
    if (uid == null) return;
    final current = session.profile ?? UserProfile(uid: uid);
    await ref
        .read(sessionProvider.notifier)
        .saveProfile(
          current.copyWith(
            displayName: _nameController.text.trim(),
            birthDate: _birthDate,
            photoBase64: _photoBase64,
            languageKey: AppLocales.keyOf(ref.read(appLocaleProvider)),
            termsAccepted: _terms,
            privacyAccepted: _privacy,
            onboarded: true,
          ),
        );
  }

  void _back() {
    if (_step > 0) setState(() => _step--);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    final body = switch (_step) {
      0 => Column(
        children: [
          Text(l10n.onboardingNameTitle, style: textTheme.headlineSmall),
          const SizedBox(height: 16),
          TextField(
            controller: _nameController,
            maxLength: 30,
            decoration: InputDecoration(hintText: l10n.onboardingNameHint),
            onChanged: (_) => setState(() {}),
          ),
          if (_nameController.text.isNotEmpty &&
              !isValidDisplayName(_nameController.text))
            Text(
              l10n.onboardingNameError,
              style: TextStyle(color: colors.error),
            ),
        ],
      ),
      1 => Column(
        children: [
          Text(l10n.onboardingBirthTitle, style: textTheme.headlineSmall),
          const SizedBox(height: 16),
          DuoButton(
            label: _birthDate == null
                ? l10n.onboardingBirthPick
                : _birthDate!.toIso8601String().split('T').first,
            onPressed: _pickBirthDate,
          ),
          if (_showBirthError)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Text(
                l10n.onboardingBirthAdultOnly,
                style: TextStyle(color: colors.error),
                textAlign: TextAlign.center,
              ),
            ),
        ],
      ),
      2 => Column(
        children: [
          Text(l10n.onboardingPhotoTitle, style: textTheme.headlineSmall),
          const SizedBox(height: 8),
          Text(l10n.onboardingPhotoBody, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          DuoButton(label: l10n.onboardingPhotoAdd, onPressed: _pickPhoto),
          TextButton(
            onPressed: () => setState(() => _photoBase64 = null),
            child: Text(l10n.onboardingPhotoSkip),
          ),
        ],
      ),
      3 => Column(
        children: [
          Text(l10n.onboardingLanguageTitle, style: textTheme.headlineSmall),
          const SizedBox(height: 16),
          for (final locale in AppLocales.supported)
            RadioListTile<Locale>(
              title: Text(_languageNames[AppLocales.keyOf(locale)] ?? ''),
              value: locale,
              groupValue: ref.watch(appLocaleProvider),
              onChanged: (value) {
                if (value != null) {
                  unawaited(
                    ref.read(appLocaleProvider.notifier).setLocale(value),
                  );
                }
              },
            ),
        ],
      ),
      _ => Column(
        children: [
          Text(l10n.onboardingConsentTitle, style: textTheme.headlineSmall),
          const SizedBox(height: 16),
          CheckboxListTile(
            value: _terms,
            onChanged: (v) => setState(() => _terms = v ?? false),
            title: Text(l10n.onboardingConsentTerms),
          ),
          CheckboxListTile(
            value: _privacy,
            onChanged: (v) => setState(() => _privacy = v ?? false),
            title: Text(l10n.onboardingConsentPrivacy),
          ),
          if (!_canContinue)
            Text(l10n.onboardingConsentRequired, textAlign: TextAlign.center),
        ],
      ),
    };

    final isLast = _step == _stepCount - 1;
    final nextEnabled = !_saving && _canContinue;

    return Scaffold(
      body: TimeGradientBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                LinearProgressIndicator(value: (_step + 1) / _stepCount),
                const SizedBox(height: 24),
                Expanded(child: SingleChildScrollView(child: body)),
                Row(
                  children: [
                    if (_step > 0)
                      TextButton(
                        onPressed: _saving ? null : _back,
                        child: Text(l10n.onboardingBack),
                      ),
                    const Spacer(),
                    SizedBox(
                      width: 180,
                      child: DuoButton(
                        label: isLast
                            ? l10n.onboardingFinish
                            : l10n.onboardingNext,
                        onPressed: nextEnabled ? _next : null,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
